Sistema experto de reservas de hotel en Prolog
Matemáticas Discretas I - Universidad del Valle

Archivos:
  prolog/hotel.pl        programa oficial para GNU Prolog
  index.html             página del proyecto
  css/estilo.css         estilos de la página
  js/app.js              consultas a Tau Prolog desde el navegador
  js/tau-prolog.min.js   intérprete de Prolog para el navegador
  informe.txt            informe del trabajo

Ejecutar el programa oficial:
  Linux o macOS:  gplc prolog/hotel.pl -o hotel && ./hotel
  Windows:        gplc prolog/hotel.pl -o hotel.exe && hotel.exe
  También sirve:  gprolog --consult-file prolog/hotel.pl

En SWI-Prolog se puede cargar con "swipl prolog/hotel.pl". Para hacer
consultas interactivas hay que comentar la línea ":- initialization(main).".

Probar la página en local (no abrir index.html con doble clic):
  python -m http.server 8000
  o con Node.js:  npx http-server -p 8000
  Abrir http://localhost:8000

Publicar en GitHub Pages:
  El workflow .github/workflows/pages.yml publica el sitio al subir a main.
  También sirve Settings > Pages > Deploy from a branch > main > /(root).
