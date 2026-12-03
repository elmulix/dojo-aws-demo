const test = require('node:test');
const assert = require('node:assert');
const { sumar, restar, dividir, multiplicar } = require('../src/calc');

test('sumar', () => {
  assert.strictEqual(sumar(2, 3), 5);
});

test('restar', () => {
  assert.strictEqual(restar(10, 4), 6);
});

test('dividir entre cero lanza error', () => {
  assert.throws(() => dividir(1, 0), /cero/);
});

test('multiplicar', () => {
  assert.strictEqual(multiplicar(4, 5), 20);
});
