// Lo único que la extensión decide por su cuenta: si la salida del ejecutable
// sirve y qué mostrar cuando no. Sin dependencias de GNOME, para probarlo.

// Igual que DesktopWidgetConstants.schema.
const SCHEMA = 1;
// Igual que RoutineConstants.schema.
const WHEEL_SCHEMA = 1;
const RETRY_SECONDS = 60;

const FALLBACK_TITLE = 'Vista diaria';
const WHEEL_TITLE = 'Ahora';
const FAILED = 'No se pudo actualizar';
const KEPT = 'Se muestra el último dato.';
const NEVER = 'Sin dato anterior.';

const parse = (text, schema, hasContent) => {
    const document = JSON.parse(text);
    const usable = document?.schema === schema &&
        Number.isInteger(document.refreshSeconds) &&
        document.refreshSeconds > 0 &&
        hasContent(document);
    if (!usable)
        throw new Error('formato inesperado');
    return document;
};

const failure = (last, reason) =>
    `${FAILED} (${reason}). ${last ? KEPT : NEVER}`;

export const parseDocument = text =>
    parse(text, SCHEMA, document => Array.isArray(document.blocks));

// Todo va a lo ancho hasta el primer bloque que pide columna; el pie, desde
// el que lo marca, vuelve a ir a lo ancho.
export const splitColumns = blocks => {
    const preamble = [];
    const columns = [];
    const footer = [];
    blocks.forEach(item => {
        if (item.startsFooter || footer.length > 0)
            footer.push(item);
        else if (item.newColumn)
            columns.push([item]);
        else
            (columns.at(-1) ?? preamble).push(item);
    });
    return {preamble, columns, footer};
};

// Sin archivo de avisos (`hidden`) o con él ilegible (`alert`) no hay rueda.
export const parseWheelDocument = text =>
    parse(text, WHEEL_SCHEMA, ({hidden, alert, wheel, marks, current}) => {
        if (hidden === true || typeof alert === 'string')
            return true;
        return Array.isArray(wheel) && Array.isArray(marks) &&
            (current === undefined || Array.isArray(current.entries));
    });

export const failedWheelDocument = (last, reason) => ({
    schema: WHEEL_SCHEMA,
    title: WHEEL_TITLE,
    ...(last?.hidden ? {} : last),
    refreshSeconds: RETRY_SECONDS,
    alert: failure(last, reason),
});

export const failedDocument = (last, reason) => {
    const alert = {kind: 'alert', text: failure(last, reason)};
    return {
        schema: SCHEMA,
        refreshSeconds: RETRY_SECONDS,
        title: last?.title ?? FALLBACK_TITLE,
        updated: last?.updated ?? '',
        blocks: [alert, ...(last?.blocks ?? [])],
    };
};
