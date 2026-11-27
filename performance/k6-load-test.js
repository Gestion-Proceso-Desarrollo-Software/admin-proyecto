import http from 'k6/http';
import { check, group, sleep } from 'k6';
import { Rate, Trend } from 'k6/metrics';

// Metricas personalizadas
const errorRate = new Rate('errores_funcionales');
const backendLatency = new Trend('latencia_buscar_proyectos');

// URLs configurables por variables de entorno (Railway o Local)
const FRONTEND_URL = __ENV.FRONTEND_URL || 'http://localhost:8080';
const BACKEND_URL  = __ENV.BACKEND_URL  || 'http://localhost:8081';

export const options = {
  // Carga controlada y segura para Railway (rampa hasta 20 VUs durante 50s)
  stages: [
    { duration: '10s', target: 5 },  // Warm-up: 5 usuarios concurrentes
    { duration: '25s', target: 15 }, // Carga sostenida: 15 usuarios concurrentes
    { duration: '10s', target: 20 }, // Pico controlado (Stress suave): 20 usuarios
    { duration: '5s',  target: 0 },  // Cool-down
  ],
  thresholds: {
    http_req_failed: ['rate<0.02'],               // Menos del 2% de errores HTTP
    http_req_duration: ['p(95)<800', 'p(99)<1500'], // p95 < 800ms, p99 < 1500ms
    errores_funcionales: ['rate<0.02'],
    latencia_buscar_proyectos: ['p(95)<600'],
  },
};

export default function () {
  const jsonHeaders = { headers: { 'Content-Type': 'application/json' } };

  group('1. Frontend Thymeleaf - Paginas Publicas', () => {
    const resLogin = http.get(`${FRONTEND_URL}/login`);
    const okLogin = check(resLogin, {
      'GET /login responde HTTP 200': (r) => r.status === 200,
      'GET /login contiene formulario': (r) => r.body && r.body.includes('login'),
    });
    errorRate.add(!okLogin);
  });

  group('2. Backend API - Consulta de Proyectos y Detalle', () => {
    const resProyectos = http.post(`${BACKEND_URL}/buscarProyectos`, null, jsonHeaders);
    backendLatency.add(resProyectos.timings.duration);

    const okProyectos = check(resProyectos, {
      'POST /buscarProyectos responde HTTP 200': (r) => r.status === 200,
      'POST /buscarProyectos devuelve JSON array': (r) => r.body && r.body.startsWith('['),
    });
    errorRate.add(!okProyectos);

    const resDetalle = http.get(`${BACKEND_URL}/buscarProyecto?id_proyecto=197`);
    check(resDetalle, {
      'GET /buscarProyecto?id_proyecto=197 responde 200': (r) => r.status === 200,
    });
  });

  group('3. Backend API - Consulta de Usuarios y Tareas', () => {
    const resUsuarios = http.post(`${BACKEND_URL}/buscarUsuarios`, null, jsonHeaders);
    check(resUsuarios, {
      'POST /buscarUsuarios responde HTTP 200': (r) => r.status === 200,
    });

    const payloadTarea = JSON.stringify({ id_proyecto: 197 });
    const resTareas = http.post(`${BACKEND_URL}/getTarea`, payloadTarea, jsonHeaders);
    check(resTareas, {
      'POST /getTarea responde HTTP 200': (r) => r.status === 200,
    });
  });

  sleep(1);
}
