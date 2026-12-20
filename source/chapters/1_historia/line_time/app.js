document.addEventListener('DOMContentLoaded', () => {

  /* 1. Construir y montar el diagrama SVG */
  const svg = DiagramController.build();
  document.getElementById('canvas').appendChild(svg);

  /* 2. Inicializar el router de eventos (todo lo interactivo) */
  EventRouter.init();

  /* Log de diagnóstico */
  console.info(
    '%c Historia IA · Ishikawa\n%c ' + HITOS.length + ' hitos · ' + CATS.length + ' categorías',
    'color:#00d4ff;font-family:Cinzel,serif;font-size:12px;font-weight:bold;',
    'color:#6ea8bb;font-size:10px;'
  );

});
