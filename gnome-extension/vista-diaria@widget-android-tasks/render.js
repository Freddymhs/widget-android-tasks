// Pinta los bloques tal como llegan.
import Pango from 'gi://Pango';
import St from 'gi://St';

const STYLE = 'vista-diaria';

const label = (text, styleClass, {wrap = false, expand = false} = {}) => {
    const actor = new St.Label({
        text,
        style_class: `${STYLE}-${styleClass}`,
        x_expand: expand,
    });
    actor.clutter_text.line_wrap = wrap;
    actor.clutter_text.line_wrap_mode = Pango.WrapMode.WORD_CHAR;
    actor.clutter_text.ellipsize = wrap
        ? Pango.EllipsizeMode.NONE
        : Pango.EllipsizeMode.END;
    return actor;
};

const row = ({text, detail, side, overdue, wrap}) => {
    const box = new St.BoxLayout({vertical: true, style_class: `${STYLE}-row`});
    const line = new St.BoxLayout();
    line.add_child(label(text, 'text', {wrap, expand: true}));
    if (side)
        line.add_child(label(side, overdue ? 'overdue' : 'side'));
    box.add_child(line);
    if (detail)
        box.add_child(label(detail, 'detail'));
    return box;
};

const block = item => {
    if (item.kind === 'row')
        return row(item);
    return label(item.text, item.kind, {wrap: item.kind === 'alert'});
};

export const render = (card, document) => {
    card.destroy_all_children();
    const header = new St.BoxLayout();
    header.add_child(label(document.title, 'title', {expand: true}));
    header.add_child(label(document.updated, 'side'));
    card.add_child(header);
    document.blocks.forEach(item => card.add_child(block(item)));
};
