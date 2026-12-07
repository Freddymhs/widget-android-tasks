// Pinta los bloques tal como llegan: cada fila en las líneas que pide, y
// repartidos en lo ancho, las columnas y el pie.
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

// En una línea Pango corta solo; en dos, con el alto limitado en la hoja de
// estilos.
const cut = (text, styleClass, lines) => {
    const actor = label(text, styleClass, {wrap: lines > 1, expand: true});
    actor.clutter_text.ellipsize = Pango.EllipsizeMode.END;
    return actor;
};

// En lo grande el plazo va delante, para leerlo primero.
const row = ({text, side, overdue, large, lines}) => {
    const box = new St.BoxLayout({style_class: `${STYLE}-row`});
    const size = large ? 'big' : 'text';
    const title = cut(text, lines > 1 ? `${size}-two` : size, lines);
    if (large) {
        const when = overdue ? 'when-overdue' : 'when';
        box.add_child(label(side ?? '', when, {wrap: false}));
    }
    box.add_child(title);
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
    const {preamble, columns, footer} = splitColumns(document.blocks);
    preamble.forEach(item => card.add_child(block(item)));
    if (columns.length > 0)
        card.add_child(columnsBox(columns));
    if (footer.length > 0) {
        const box = verticalBox(`${STYLE}-footer`);
        footer.forEach(item => box.add_child(block(item)));
        card.add_child(box);
    }
};
