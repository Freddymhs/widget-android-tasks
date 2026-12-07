// Pinta los bloques tal como llegan: el texto partido en líneas si no cabe,
// salvo los títulos de lista, que se cortan, y repartidos en columnas.
import Clutter from 'gi://Clutter';
import Pango from 'gi://Pango';
import St from 'gi://St';

import {splitColumns} from './model.js';

const STYLE = 'vista-diaria';

export const label = (text, styleClass, {wrap = true, expand = false} = {}) => {
    const actor = new St.Label({
        text,
        style_class: `${STYLE}-${styleClass}`,
        x_expand: expand,
    });
    actor.clutter_text.line_wrap = wrap;
    actor.clutter_text.line_wrap_mode = Pango.WrapMode.WORD_CHAR;
    actor.clutter_text.ellipsize = Pango.EllipsizeMode.NONE;
    return actor;
};

export const verticalBox = styleClass => new St.BoxLayout({
    vertical: true,
    style_class: styleClass,
    request_mode: Clutter.RequestMode.HEIGHT_FOR_WIDTH,
    x_expand: true,
});

// Con el alto limitado en la hoja de estilos, Pango corta con «…».
const clamped = text => {
    const actor = label(text, 'clamp', {expand: true});
    actor.clutter_text.ellipsize = Pango.EllipsizeMode.END;
    return actor;
};

const row = ({text, detail, side, overdue, clamp}) => {
    const box = verticalBox(`${STYLE}-row`);
    const line = new St.BoxLayout();
    line.add_child(clamp ? clamped(text) : label(text, 'text', {expand: true}));
    if (side)
        line.add_child(label(side, overdue ? 'overdue' : 'side', {wrap: false}));
    box.add_child(line);
    if (detail)
        box.add_child(label(detail, 'detail'));
    return box;
};

const block = item =>
    item.kind === 'row' ? row(item) : label(item.text, item.kind);

const columnsBox = columns => {
    const box = new St.BoxLayout({
        request_mode: Clutter.RequestMode.HEIGHT_FOR_WIDTH,
        x_expand: true,
        style_class: `${STYLE}-columns`,
    });
    box.layout_manager.homogeneous = true;
    columns.forEach(blocks => {
        const column = verticalBox(`${STYLE}-column`);
        blocks.forEach(item => column.add_child(block(item)));
        box.add_child(column);
    });
    return box;
};

export const render = (card, document) => {
    card.destroy_all_children();
    const header = new St.BoxLayout();
    header.add_child(label(document.title, 'title', {expand: true}));
    header.add_child(label(document.updated, 'side', {wrap: false}));
    card.add_child(header);
    const {preamble, columns} = splitColumns(document.blocks);
    preamble.forEach(item => card.add_child(block(item)));
    if (columns.length > 0)
        card.add_child(columnsBox(columns));
};
