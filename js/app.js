const MARCA = '% ===== PRUEBAS (solo GNU Prolog) =====';
let programa = '';

// Carga el archivo Prolog y prepara la tabla de habitaciones
function iniciar() {
  fetch('prolog/hotel.pl')
    .then(function (respuesta) {
      if (!respuesta.ok) {
        throw new Error('No se pudo cargar hotel.pl');
      }
      return respuesta.text();
    })
    .then(function (texto) {
      document.getElementById('codigo-prolog').textContent = texto;
      const corte = texto.indexOf(MARCA);
      programa = corte >= 0 ? texto.slice(0, corte) : texto;
      programa = programa.replace(/:- initialization\(main\)\./, '');
      return cargarHabitaciones();
    })
    .catch(function (error) {
      document.querySelector('#tabla-habitaciones tbody').innerHTML =
        '<tr><td colspan="5">No se pudo cargar el programa. Use un servidor local.</td></tr>';
      console.error(error);
    });
}

// Crea una sesión de Tau Prolog con los hechos y las reglas
function nuevaSesion() {
  return new Promise(function (resolve, reject) {
    const sesion = pl.create(1000);
    sesion.consult(programa, {
      success: function () { resolve(sesion); },
      error: function (e) { reject(e); }
    });
  });
}

// Ejecuta una consulta y devuelve todas sus respuestas
function consultar(consulta) {
  return nuevaSesion().then(function (sesion) {
    return new Promise(function (resolve, reject) {
      sesion.query(consulta, {
        success: function () {
          const respuestas = [];
          function siguiente() {
            sesion.answer({
              success: function (respuesta) {
                respuestas.push(respuesta);
                siguiente();
              },
              fail: function () { resolve(respuestas); },
              error: function (e) { reject(e); }
            });
          }
          siguiente();
        },
        error: function (e) { reject(e); }
      });
    });
  });
}

function valor(respuesta, nombre) {
  const termino = respuesta.lookup(nombre);
  return termino === null ? '' : termino.toString();
}

async function cargarHabitaciones() {
  const cuerpo = document.querySelector('#tabla-habitaciones tbody');
  const respuestas = await consultar(
    'habitacion(Num, Tipo, Capacidad, Precio), ' +
    '(disponible(Num) -> Estado = disponible ; Estado = no_disponible).'
  );

  cuerpo.innerHTML = '';
  respuestas.forEach(function (respuesta) {
    const fila = document.createElement('tr');
    const estado = valor(respuesta, 'Estado');
    fila.innerHTML =
      '<td>' + valor(respuesta, 'Num') + '</td>' +
      '<td>' + valor(respuesta, 'Tipo') + '</td>' +
      '<td>' + valor(respuesta, 'Capacidad') + '</td>' +
      '<td>$' + Number(valor(respuesta, 'Precio')).toLocaleString('es-CO') + '</td>' +
      '<td class="' + (estado === 'disponible' ? '' : 'no-disponible') + '">' +
      (estado === 'disponible' ? 'disponible' : 'no disponible') + '</td>';
    cuerpo.appendChild(fila);
  });
}

document.getElementById('form-reserva').addEventListener('submit', async function (evento) {
  evento.preventDefault();

  const num = parseInt(document.getElementById('num').value);
  const personas = parseInt(document.getElementById('personas').value);
  const noches = parseInt(document.getElementById('noches').value);
  const presupuesto = parseInt(document.getElementById('presupuesto').value);
  const resultado = document.getElementById('resultado');

  if (isNaN(num) || isNaN(personas) || isNaN(noches) || isNaN(presupuesto)) {
    resultado.className = 'rechazada';
    resultado.textContent = 'Complete todos los campos.';
    return;
  }

  resultado.className = '';
  resultado.textContent = 'Consultando...';

  try {
    const validas = await consultar(
      'reserva_valida(' + num + ', ' + personas + ', ' + noches + ', ' + presupuesto + ', Total).'
    );

    if (validas.length > 0) {
      const total = Number(valor(validas[0], 'Total'));
      resultado.className = 'valida';
      resultado.textContent = 'Reserva válida. Total: $' + total.toLocaleString('es-CO');
      return;
    }

    const rechazos = await consultar(
      'razon_rechazo(' + num + ', ' + personas + ', ' + noches + ', ' + presupuesto + ', Motivo).'
    );

    resultado.className = 'rechazada';
    if (rechazos.length > 0) {
      resultado.textContent = 'Reserva rechazada: ' + valor(rechazos[0], 'Motivo') + '.';
    } else {
      resultado.textContent = 'La reserva no es válida.';
    }
  } catch (error) {
    resultado.className = 'rechazada';
    resultado.textContent = 'Ocurrió un error al consultar el programa.';
    console.error(error);
  }
});

document.addEventListener('DOMContentLoaded', iniciar);
