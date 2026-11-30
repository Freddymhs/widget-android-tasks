// Lo único que la extensión decide por su cuenta: si la salida del ejecutable
// sirve y qué mostrar cuando no. Sin dependencias de GNOME, para probarlo.

// Igual que DesktopWidgetConstants.schema.
const SCHEMA = 1;
const RETRY_SECONDS = 60;

const FALLBACK_TITLE = 'Vista diaria';
const FAILED = 'No se pudo actualizar';
const KEPT = 'Se muestra el último dato.';
const NEVER = 'Sin dato anterior.';

export const parseDocument = text => {
    const document = JSON.parse(text);
    const usable = document?.schema === SCHEMA &&
        Array.isArray(document.blocks) &&
        Number.isInteger(document.refreshSeconds) &&
        document.refreshSeconds > 0;
    if (!usable)
        throw new Error('formato inesperado');
    return document;
};

export const failedDocument = (last, reason) => {
    const suffix = last ? KEPT : NEVER;
    const alert = {kind: 'alert', text: `${FAILED} (${reason}). ${suffix}`};
    return {
        schema: SCHEMA,
        refreshSeconds: RETRY_SECONDS,
        title: last?.title ?? FALLBACK_TITLE,
        updated: last?.updated ?? '',
        blocks: [alert, ...(last?.blocks ?? [])],
    };
};
