// La tarjeta «Ahora»: un tambor de horas con la actual al centro y, al lado,
// qué toca. Pinta lo que llega; las reglas viven en Dart.
import Clutter from 'gi://Clutter';
import St from 'gi://St';

import {label, verticalBox} from './render.js';

const STYLE = 'vista-diaria';
// Cuánto se acuesta, encoge y apaga cada fila al alejarse del centro. El giro
// del tambor se imita achatando: rotar de verdad (rotation_angle_x) rompe el
// texto de las filas de arriba.
const TILT_RADIANS = Math.PI / 10;
const SHRINK = 0.08;
const FADE = 75;
const OPAQUE = 255;
const SEPARATOR = ' · ';

const drumRow = (offset, time) => {
    const distance = Math.abs(offset);
    const actor = label(
        time, offset === 0 ? 'wheel-now' : 'wheel-time', {wrap: false});
    const scale = 1 - distance * SHRINK;
    actor.set_pivot_point(0.5, 0.5);
    actor.set({
        x_align: Clutter.ActorAlign.CENTER,
        scale_x: scale,
        scale_y: scale * Math.cos(distance * TILT_RADIANS),
        opacity: OPAQUE - distance * FADE,
    });
    return actor;
};

// Las filas que faltan quedan vacías para que la actual no salga del centro.
const drum = rows => {
    const reach = Math.max(0, ...rows.map(row => Math.abs(row.offset)));
    const times = new Map(rows.map(row => [row.offset, row.time]));
    const box = new St.BoxLayout({
        vertical: true,
        style_class: `${STYLE}-wheel`,
        y_align: Clutter.ActorAlign.CENTER,
    });
    for (let offset = -reach; offset <= reach; offset++)
        box.add_child(drumRow(offset, times.get(offset) ?? ' '));
    return box;
};

const entry = ({action, command, detail, rare}) => {
    const box = verticalBox(`${STYLE}-row`);
    box.add_child(label(action, rare ? 'rare' : 'action'));
    if (command)
        box.add_child(label(command, 'command'));
    if (detail)
        box.add_child(label(detail, 'detail'));
    return box;
};

const agenda = ({title, current, next, marks}) => {
    const box = verticalBox(`${STYLE}-agenda`);
    const header = new St.BoxLayout();
    const heading = current ? [title, current.time].join(SEPARATOR) : title;
    header.add_child(label(heading, 'title', {expand: true}));
    if (current?.untilText)
        header.add_child(label(current.untilText, 'side', {wrap: false}));
    box.add_child(header);
    current?.entries.forEach(item => box.add_child(entry(item)));
    if (marks.length > 0)
        box.add_child(label(marks.join(SEPARATOR), 'mark'));
    if (next)
        box.add_child(label(`${next.label}: ${next.text}`, 'note'));
    return box;
};

export const renderWheel = (card, document) => {
    card.destroy_all_children();
    if (document.alert)
        card.add_child(label(document.alert, 'alert'));
    if (!document.wheel)
        return;
    const body = new St.BoxLayout({x_expand: true});
    body.add_child(drum(document.wheel));
    body.add_child(agenda(document));
    card.add_child(body);
};
