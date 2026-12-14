// Conecta la pagina con Oracle por medio de ServidorWeb.java.
'use strict';

const $ = (selector) => document.querySelector(selector);
const colones = (valor) => '₡' + Number(valor).toLocaleString('es-CR', { maximumFractionDigits: 0 });

async function llamarApi(accion, datos, consulta = '') {
    const opciones = datos ? { method: 'POST', body: new URLSearchParams(datos) } : {};
    const respuesta = await fetch('api?accion=' + accion + consulta, opciones);
    const resultado = await respuesta.json();
    if (!resultado.ok) throw new Error(resultado.error);
    return resultado.datos;
}

// Ejecuta una accion y muestra el resultado o el error que devuelve la base
async function ejecutar(aviso, accion) {
    try {
        aviso.textContent = 'Guardando en Oracle...';
        aviso.style.color = 'black';
        aviso.textContent = await accion();
        aviso.style.color = '#176b35';
    } catch (e) {
        aviso.textContent = e.message;
        aviso.style.color = '#b00020';
    }
}

const marcadas = () => [...document.querySelectorAll('#lista-prendas input:checked')];

function actualizarTotal() {
    $('#total').textContent = colones(marcadas().reduce((suma, c) => suma + Number(c.dataset.precio), 0));
    document.querySelectorAll('.producto').forEach((tarjeta) => {
        const casilla = document.getElementById('prenda-' + tarjeta.dataset.id);
        tarjeta.classList.toggle('en-carrito', Boolean(casilla?.checked));
    });
}

async function cargarPrendas() {
    const prendas = await llamarApi('prendas');
    const lista = $('#lista-prendas');
    lista.replaceChildren();
    prendas.filter((p) => p[4] === 'DISPONIBLE').forEach(([id, nombre, talla, precio]) => {
        const fila = document.createElement('label');
        const casilla = document.createElement('input');
        casilla.type = 'checkbox';
        casilla.id = 'prenda-' + id;
        casilla.value = id;
        casilla.dataset.precio = precio;
        fila.append(casilla, ` ${nombre}${talla ? ' | Talla ' + talla : ''} | ${colones(precio)}`);
        lista.append(fila);
    });
    if (!lista.children.length) lista.textContent = 'No hay prendas disponibles.';

    // Cada foto del catalogo se une con PRENDA por el nombre (texto alt de la imagen)
    document.querySelectorAll('.producto').forEach((tarjeta) => {
        const prenda = prendas.find((p) => p[1] === tarjeta.querySelector('img').alt);
        const etiqueta = tarjeta.querySelector('span') || tarjeta.appendChild(document.createElement('span'));
        const disponible = prenda?.[4] === 'DISPONIBLE';
        tarjeta.dataset.id = prenda ? prenda[0] : '';
        tarjeta.classList.toggle('vendida', !disponible);
        etiqueta.textContent = !prenda ? 'Sin registrar' : disponible ? colones(prenda[3]) : 'VENDIDA';
    });
    actualizarTotal();
}

async function cargarClientes() {
    const clientes = await llamarApi('clientes');
    $('#cliente').replaceChildren(new Option('Seleccione un cliente', ''), ...clientes.map(([id, nombre]) => new Option(`${nombre} (#${id})`, id)));
}

async function cargarVentas() {
    const ventas = await llamarApi('ventas');
    $('#lista-ventas').replaceChildren(...ventas.map(([venta, pedido, fecha, cliente, pago, total, estado]) => {
        const fila = document.createElement('tr');
        [venta, fecha.slice(0, 16), cliente, pago, colones(total), estado].forEach((dato) => { fila.insertCell().textContent = dato; });
        const acciones = fila.insertCell();
        const ver = document.createElement('button');
        ver.textContent = 'Ver';
        ver.onclick = () => ejecutar($('#aviso-ventas'), async () => {
            const prendas = await llamarApi('detalle', null, '&pedido=' + pedido);
            return `Venta ${venta}: ` + prendas.map((p) => `${p[1]} (${colones(p[3])})`).join(', ');
        });
        acciones.append(ver);
        if (estado === 'Completado') {
            const anular = document.createElement('button');
            anular.textContent = 'Anular';
            anular.onclick = () => confirm(`¿Anular la venta ${venta}?`) && ejecutar($('#aviso-ventas'), async () => {
                const mensaje = await llamarApi('anular', { venta });
                await Promise.all([cargarPrendas(), cargarVentas()]);
                return mensaje;
            });
            acciones.append(anular);
        }
        return fila;
    }));
}

$('#lista-prendas').addEventListener('change', actualizarTotal);

document.querySelectorAll('.producto').forEach((tarjeta) => tarjeta.addEventListener('click', () => {
    document.getElementById('prenda-' + tarjeta.dataset.id)?.click();
}));

$('.formulario-perfil').addEventListener('submit', (evento) => {
    evento.preventDefault();
    const formulario = evento.target;
    ejecutar($('#aviso-perfil'), async () => {
        const mensaje = await llamarApi('registrar_cliente', new FormData(formulario));
        formulario.reset();
        await cargarClientes();
        return mensaje;
    });
});

$('#comprar').addEventListener('click', () => ejecutar($('#aviso-carrito'), async () => {
    const mensaje = await llamarApi('comprar', {
        cliente: $('#cliente').value, pago: $('#pago').value, prendas: marcadas().map((c) => c.value).join(',')
    });
    await Promise.all([cargarPrendas(), cargarVentas()]);
    return mensaje;
}));

ejecutar($('#aviso-carrito'), async () => {
    await Promise.all([cargarPrendas(), cargarClientes(), cargarVentas()]);
    return 'Conectado a Oracle';
});
