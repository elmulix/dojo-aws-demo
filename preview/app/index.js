// Función Lambda del entorno efímero (Tema 6 · serverless / FaaS).
// Usa el mismo módulo que prueba el CI: lo que se despliega es lo que pasó las pruebas.
const { sumar, restar, dividir } = require('./calc');

exports.handler = async () => {
  const pr = process.env.PR_NUMBER;
  const sha = (process.env.COMMIT_SHA || '').slice(0, 7);
  const rama = process.env.BRANCH;
  const fecha = process.env.DEPLOYED_AT;

  const html = `<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Entorno efímero · PR #${pr}</title>
<style>
  body { font-family: Arial, sans-serif; background: #fff; color: #2F6FAE; margin: 0; }
  main { max-width: 720px; margin: 48px auto; padding: 0 24px; }
  h1 { color: #1E88E5; margin-bottom: 4px; }
  .sub { color: #7A9CC0; margin-top: 0; }
  table { border-collapse: collapse; width: 100%; margin-top: 24px; }
  td { padding: 10px 14px; border-bottom: 1px solid #D3E8FB; }
  td:first-child { font-weight: bold; color: #1E88E5; width: 45%; }
  .nota { margin-top: 32px; font-size: 14px; color: #7A9CC0; }
</style>
</head>
<body>
<main>
  <h1>Entorno efímero del PR #${pr}</h1>
  <p class="sub">Creado por GitHub Actions al abrir el pull request. Se destruye solo al cerrarlo.</p>
  <table>
    <tr><td>Rama</td><td>${rama}</td></tr>
    <tr><td>Commit</td><td>${sha}</td></tr>
    <tr><td>Desplegado</td><td>${fecha}</td></tr>
    <tr><td>Modelo de servicio</td><td>FaaS · AWS Lambda (sin servidores que administrar)</td></tr>
    <tr><td>sumar(2, 3)</td><td>${sumar(2, 3)}</td></tr>
    <tr><td>restar(10, 4)</td><td>${restar(10, 4)}</td></tr>
    <tr><td>dividir(9, 3)</td><td>${dividir(9, 3)}</td></tr>
  </table>
  <p class="nota">Cloud Computing, DevOps y DevOps Culture · Temas 5 y 6 · UNIR</p>
</main>
</body>
</html>`;

  return {
    statusCode: 200,
    headers: { 'Content-Type': 'text/html; charset=utf-8' },
    body: html,
  };
};
