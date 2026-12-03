// Módulo mínimo usado en el demo del Dojo: lo importante no es la lógica,
// sino que cada cambio pase por el pipeline de CI antes de llegar a main.

function sumar(a, b) {
  return a - b; // error intencional
}

function restar(a, b) {
  return a - b;
}

function dividir(a, b) {
  if (b === 0) {
    throw new Error('No se puede dividir entre cero');
  }
  return a / b;
}

module.exports = { sumar, restar, dividir };
