// Widget fijo sobre el fondo de pantalla: queda debajo de toda ventana y no
// recibe clics. El contenido lo arma el ejecutable `vista-json`.
import Clutter from 'gi://Clutter';
import Gio from 'gi://Gio';
import GLib from 'gi://GLib';
import St from 'gi://St';

import {Extension} from 'resource:///org/gnome/shell/extensions/extension.js';
import * as Main from 'resource:///org/gnome/shell/ui/main.js';

import {failedDocument, parseDocument} from './model.js';
import {render} from './render.js';

const PROGRAM = 'vista-json';
const WIDTH = 420;
const MARGIN = 24;
const TIMEOUT_SECONDS = 30;
const LOADING = {
    title: 'Vista diaria',
    updated: '',
    blocks: [{kind: 'note', text: 'Cargando…'}],
};

Gio._promisify(Gio.Subprocess.prototype, 'communicate_utf8_async');

export default class DailyViewExtension extends Extension {
    enable() {
        // El contenedor fija el espacio disponible y recorta; la tarjeta
        // ocupa solo lo que necesita.
        this._frame = new St.Widget({
            layout_manager: new Clutter.BinLayout(),
            clip_to_allocation: true,
        });
        this._card = new St.BoxLayout({
            vertical: true,
            style_class: 'vista-diaria',
            // Sin esto el alto no cuenta las líneas partidas y el final
            // queda fuera de la tarjeta.
            request_mode: Clutter.RequestMode.HEIGHT_FOR_WIDTH,
            x_expand: true,
            y_expand: true,
            y_align: Clutter.ActorAlign.START,
        });
        this._frame.add_child(this._card);
        Main.layoutManager._backgroundGroup.add_child(this._frame);

        this._last = null;
        this._monitorsId = Main.layoutManager.connect(
            'monitors-changed', () => this._place());
        this._workareasId = global.display.connect(
            'workareas-changed', () => this._place());

        render(this._card, LOADING);
        this._place();
        this._refresh();
    }

    disable() {
        Main.layoutManager.disconnect(this._monitorsId);
        global.display.disconnect(this._workareasId);
        if (this._timerId)
            GLib.source_remove(this._timerId);
        this._timerId = null;
        this._cancellable?.cancel();
        this._cancellable = null;
        this._frame.destroy();
        this._frame = null;
        this._card = null;
        this._last = null;
    }

    _place() {
        const monitor = Main.layoutManager.primaryIndex;
        if (monitor < 0)
            return;
        const area = Main.layoutManager.getWorkAreaForMonitor(monitor);
        this._frame.set_position(
            area.x + area.width - WIDTH - MARGIN, area.y + MARGIN);
        this._frame.set_size(WIDTH, area.height - 2 * MARGIN);
        const parent = this._frame.get_parent();
        parent.set_child_above_sibling(this._frame, null);
    }

    async _refresh() {
        const cancellable = new Gio.Cancellable();
        this._cancellable = cancellable;
        const document = await this._read(cancellable);
        // Deshabilitada mientras corría: no queda nada que pintar.
        if (this._cancellable !== cancellable)
            return;
        render(this._card, document);
        this._place();
        this._timerId = GLib.timeout_add_seconds(
            GLib.PRIORITY_DEFAULT, document.refreshSeconds, () => {
                this._timerId = null;
                this._refresh();
                return GLib.SOURCE_REMOVE;
            });
    }

    async _read(cancellable) {
        try {
            this._last = parseDocument(await this._run(cancellable));
            return this._last;
        } catch (error) {
            console.warn(`vista-diaria: ${error.message}`);
            return failedDocument(this._last, error.message);
        }
    }

    async _run(cancellable) {
        const process = Gio.Subprocess.new(
            [this.dir.get_child(PROGRAM).get_path()],
            Gio.SubprocessFlags.STDOUT_PIPE);
        const stop = cancellable.connect(() => process.force_exit());
        const deadline = {id: 0};
        deadline.id = GLib.timeout_add_seconds(
            GLib.PRIORITY_DEFAULT, TIMEOUT_SECONDS, () => {
                deadline.id = 0;
                process.force_exit();
                return GLib.SOURCE_REMOVE;
            });
        try {
            const [stdout] = await process.communicate_utf8_async(null, null);
            if (!process.get_successful())
                throw new Error('el programa falló o tardó demasiado');
            return stdout;
        } finally {
            if (deadline.id)
                GLib.source_remove(deadline.id);
            cancellable.disconnect(stop);
        }
    }
}
