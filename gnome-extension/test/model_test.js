// gjs -m gnome-extension/test/model_test.js
import System from 'system';

import {
    failedDocument, failedWheelDocument, parseDocument, parseWheelDocument,
    splitColumns,
} from '../vista-diaria@widget-android-tasks/model.js';

const sample = {
    schema: 1,
    refreshSeconds: 300,
    title: 'Vista diaria',
    updated: 'Actualizado 09:00',
    blocks: [{kind: 'row', text: 'algo'}],
};

const wheelSample = {
    schema: 1,
    refreshSeconds: 60,
    title: 'Ahora',
    wheel: [{offset: 0, time: '09:00'}],
    current: {time: '09:00', entries: [{action: 'algo'}]},
    marks: [],
};

const check = (condition, message) => {
    if (!condition)
        throw new Error(message);
};

const rejects = (text, parse = parseDocument) => {
    try {
        parse(text);
    } catch {
        // El rechazo es lo que se está probando.
        return true;
    }
    return false;
};

const cases = {
    'acepta un documento válido': () => {
        check(parseDocument(JSON.stringify(sample)).blocks.length === 1, 'sin bloques');
    },
    'rechaza salida que no es JSON': () => check(rejects('boom'), 'aceptó basura'),
    'rechaza otro formato': () => {
        check(rejects(JSON.stringify({...sample, schema: 2})), 'aceptó otro schema');
    },
    'rechaza un documento sin bloques': () => {
        check(rejects(JSON.stringify({schema: 1, refreshSeconds: 300})), 'aceptó sin blocks');
    },
    'rechaza un intervalo que no sirve': () => {
        check(rejects(JSON.stringify({...sample, refreshSeconds: 0})), 'aceptó intervalo 0');
    },
    'al fallar conserva el último dato, su hora y avisa': () => {
        const result = failedDocument(sample, 'se agotó el tiempo');
        check(result.updated === 'Actualizado 09:00', 'perdió la hora');
        check(result.blocks[0].kind === 'alert', 'sin aviso');
        check(result.blocks[0].text.includes('se agotó el tiempo'), 'sin motivo');
        check(result.blocks[1].text === 'algo', 'perdió el dato');
        check(result.refreshSeconds < sample.refreshSeconds, 'no reintenta antes');
        check(sample.blocks.length === 1, 'mutó el original');
    },
    'al fallar sin dato anterior lo dice': () => {
        const result = failedDocument(null, 'sin programa');
        check(result.blocks.length === 1, 'inventó datos');
        check(result.blocks[0].text.includes('Sin dato anterior'), 'no lo dice');
    },
    'reparte: lo ancho arriba, columnas donde se pide y el pie': () => {
        const heading = (text, extra) => ({kind: 'heading', text, ...extra});
        const {preamble, columns, footer} = splitColumns([
            {kind: 'alert', text: 'a'},
            heading('hoy'),
            {kind: 'row', text: 'r'},
            heading('uno', {newColumn: true}),
            heading('dos'),
            heading('tres', {newColumn: true}),
            {kind: 'note', text: 'pie', startsFooter: true},
            {kind: 'note', text: 'fin'},
        ]);
        const texts = blocks => blocks.map(b => b.text).join();
        check(texts(preamble) === 'a,hoy,r', 'lo ancho');
        check(columns.map(texts).join('|') === 'uno,dos|tres', 'columnas');
        check(texts(footer) === 'pie,fin', 'pie');
    },
    'reparte sin columnas ni pie cuando solo hay avisos': () => {
        const {columns, footer} = splitColumns([{kind: 'alert', text: 'a'}]);
        check(columns.length === 0 && footer.length === 0, 'inventó algo');
    },
    'la rueda acepta un documento válido': () => {
        check(parseWheelDocument(JSON.stringify(wheelSample)).wheel.length === 1, 'sin filas');
    },
    'la rueda acepta estar oculta o solo con aviso': () => {
        const bare = {schema: 1, refreshSeconds: 60};
        check(!rejects(JSON.stringify({...bare, hidden: true}), parseWheelDocument), 'oculta');
        check(!rejects(JSON.stringify({...bare, alert: 'roto'}), parseWheelDocument), 'aviso');
    },
    'la rueda rechaza otro formato y un documento a medias': () => {
        const bad = [
            {...wheelSample, schema: 2},
            {...wheelSample, wheel: undefined},
            {...wheelSample, marks: undefined},
            {...wheelSample, current: {time: '09:00'}},
            {...wheelSample, refreshSeconds: 0},
        ];
        check(bad.every(one => rejects(JSON.stringify(one), parseWheelDocument)), 'aceptó uno malo');
    },
    'la rueda al fallar conserva lo último y avisa': () => {
        const result = failedWheelDocument(wheelSample, 'sin programa');
        check(result.current.time === '09:00', 'perdió el dato');
        check(result.alert.includes('sin programa'), 'sin motivo');
        check(!('alert' in wheelSample), 'mutó el original');
    },
    'la rueda al fallar sin dato anterior se puede pintar': () => {
        const result = failedWheelDocument(null, 'sin programa');
        check(!result.hidden && !result.wheel, 'inventó datos');
        check(result.alert.includes('Sin dato anterior'), 'no lo dice');
    },
};

const failures = Object.entries(cases).filter(([name, run]) => {
    try {
        run();
        return false;
    } catch (error) {
        printerr(`FALLA ${name}: ${error.message}`);
        return true;
    }
});
print(`casos: ${Object.keys(cases).length} · fallas: ${failures.length}`);
System.exit(failures.length === 0 ? 0 : 1);
