// Dos tarjetas fijas sobre el fondo de pantalla: quedan debajo de toda ventana
// y no reciben clics. Arriba la vista diaria (`vista-json`) y abajo qué toca
// ahora (`ahora-json`).
import Clutter from 'gi://Clutter';
import St from 'gi://St';

import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';

import {
    failedDocument, failedWheelDocument, parseDocument, parseWheelDocument,
} from './model.js';
import {Poller} from './poller.js';
import {render} from './render.js';
import {renderWheel} from './wheel.js';

const DAILY_PROGRAM = 'vista-json';
const WHEEL_PROGRAM = 'ahora-json';
// Del ancho del monitor principal: la vista diaria en tres columnas y, debajo,
// la tarjeta «Ahora» más angosta.
const WIDTH_FRACTION = 0.7;
const WHEEL_WIDTH_FRACTION = 0.5;
const MARGIN = 24;
// La barra inferior flota sobre el escritorio y no cuenta en el área de trabajo.
const BOTTOM_RESERVE = 72;
// Solo se ve en el primer espacio de trabajo (índice 0).
const WORKSPACE_INDEX = 0;
const LOADING = {
    title: 'Vista diaria',
    updated: '',
    blocks: [{kind: 'note', text: 'Cargando…'}],
};

const card = params => new St.BoxLayout({
    vertical: true,
    style_class: 'vista-diaria',
    // Sin esto el alto no cuenta las líneas partidas y el final queda fuera
    // de la tarjeta.
    request_mode: Clutter.RequestMode.HEIGHT_FOR_WIDTH,
    x_expand: true,
    ...params,
});

export default class DailyViewExtension extends Extension {
    enable() {
        // La columna fija el espacio disponible: la rueda toma su alto abajo y
        // la vista diaria se queda con el resto y recorta lo que no cabe.
        this._column = new St.BoxLayout({
            vertical: true,
            style_class: 'vista-diaria-stack',
        });
        const dailyFrame = new St.Widget({
            layout_manager: new Clutter.BinLayout(),
            clip_to_allocation: true,
            y_expand: true,
        });
        // Sin esto exige el alto de todo su contenido y empuja la rueda fuera.
        dailyFrame.min_height = 0;
        this._daily = card({y_expand: true, y_align: Clutter.ActorAlign.START});
        dailyFrame.add_child(this._daily);
        this._wheel = card({
            visible: false,
            x_expand: false,
            x_align: Clutter.ActorAlign.END,
        });
        this._column.add_child(dailyFrame);
        this._column.add_child(this._wheel);
        Main.layoutManager._backgroundGroup.add_child(this._column);

        this._monitorsId = Main.layoutManager.connect(
            'monitors-changed', () => this._place());
        this._workareasId = global.display.connect(
            'workareas-changed', () => this._place());
        this._workspaceId = global.workspace_manager.connect(
            'active-workspace-changed', () => this._syncWorkspace());

        render(this._daily, LOADING);
        this._place();
        this._syncWorkspace();

        this._pollers = [
            new Poller({
                path: this.dir.get_child(DAILY_PROGRAM).get_path(),
                parse: parseDocument,
                failed: failedDocument,
                onDocument: document => {
                    render(this._daily, document);
                    this._place();
                },
            }),
            new Poller({
                path: this.dir.get_child(WHEEL_PROGRAM).get_path(),
                parse: parseWheelDocument,
                failed: failedWheelDocument,
                onDocument: document => {
                    this._wheel.visible = !document.hidden;
                    if (!document.hidden)
                        renderWheel(this._wheel, document);
                },
            }),
        ];
        this._pollers.forEach(poller => poller.start());
    }

    disable() {
        Main.layoutManager.disconnect(this._monitorsId);
        global.display.disconnect(this._workareasId);
        global.workspace_manager.disconnect(this._workspaceId);
        this._pollers.forEach(poller => poller.stop());
        this._pollers = null;
        this._column.destroy();
        this._column = null;
        this._daily = null;
        this._wheel = null;
    }

    _place() {
        const monitor = Main.layoutManager.primaryIndex;
        if (monitor < 0)
            return;
        const area = Main.layoutManager.getWorkAreaForMonitor(monitor);
        const width = Math.round(area.width * WIDTH_FRACTION);
        this._wheel.width = Math.round(area.width * WHEEL_WIDTH_FRACTION);
        this._column.set_position(
            area.x + area.width - width - MARGIN, area.y + MARGIN);
        this._column.set_size(
            width, area.height - 2 * MARGIN - BOTTOM_RESERVE);
        const parent = this._column.get_parent();
        parent.set_child_above_sibling(this._column, null);
    }

    _syncWorkspace() {
        const active = global.workspace_manager.get_active_workspace_index();
        this._column.visible = active === WORKSPACE_INDEX;
    }
}
