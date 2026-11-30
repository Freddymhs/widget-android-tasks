// gjs -m gnome-extension/test/model_test.js
import System from 'system';

import {failedDocument, parseDocument} from '../vista-diaria@widget-android-tasks/model.js';

const sample = {
    schema: 1,
    refreshSeconds: 300,
    title: 'Vista diaria',
    updated: 'Actualizado 09:00',
    blocks: [{kind: 'row', text: 'algo'}],
};

const check = (condition, message) => {
    if (!condition)
        throw new Error(message);
};

const rejects = text => {
    try {
        parseDocument(text);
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
