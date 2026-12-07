// Corre un ejecutable de la extensión, valida su salida y lo repite cuando el
// propio documento lo pide.
import Gio from 'gi://Gio';
import GLib from 'gi://GLib';

const TIMEOUT_SECONDS = 30;

Gio._promisify(Gio.Subprocess.prototype, 'communicate_utf8_async');

export class Poller {
    constructor({path, parse, failed, onDocument}) {
        this._path = path;
        this._parse = parse;
        this._failed = failed;
        this._onDocument = onDocument;
        this._last = null;
        this._timerId = null;
        this._cancellable = null;
    }

    start() {
        this._refresh();
    }

    stop() {
        if (this._timerId)
            GLib.source_remove(this._timerId);
        this._timerId = null;
        this._cancellable?.cancel();
        this._cancellable = null;
    }

    async _refresh() {
        const cancellable = new Gio.Cancellable();
        this._cancellable = cancellable;
        const document = await this._read(cancellable);
        // Detenido mientras corría: no queda nada que pintar.
        if (this._cancellable !== cancellable)
            return;
        this._onDocument(document);
        this._timerId = GLib.timeout_add_seconds(
            GLib.PRIORITY_DEFAULT, document.refreshSeconds, () => {
                this._timerId = null;
                this._refresh();
                return GLib.SOURCE_REMOVE;
            });
    }

    async _read(cancellable) {
        try {
            this._last = this._parse(await this._run(cancellable));
            return this._last;
        } catch (error) {
            console.warn(`vista-diaria: ${error.message}`);
            return this._failed(this._last, error.message);
        }
    }

    async _run(cancellable) {
        const process = Gio.Subprocess.new(
            [this._path], Gio.SubprocessFlags.STDOUT_PIPE);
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
