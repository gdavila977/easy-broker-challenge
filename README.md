# 🏠 EasyBroker Challenge - Ruby API Client

Challenge técnico para consumir la API de EasyBroker y listar todas las propiedades disponibles

## 📋 Descripción

Este proyecto implementa un cliente Ruby para interactuar con la API de EasyBroker. El sistema obtiene todas las propiedades del ambiente de staging, manejando automáticamente la paginación, y presenta los títulos de todas las propiedades en consola.

## 🎯 Objetivos Cumplidos

- ✅ Consumir la API de EasyBroker para leer todas las propiedades
- ✅ Imprimir los títulos de todas las propiedades
- ✅ Incluir pruebas unitarias con Minitest
- ✅ Demostrar diseño orientado a objetos (OOP)
- ✅ Aplicar principios SOLID y código limpio
- ✅ Documentación completa con comentarios

## 🏗️ Arquitectura y Diseño

### Principios SOLID Aplicados

1. **Single Responsibility Principle (SRP)**
   - `Property`: Solo maneja la representación de una propiedad
   - `EasyBrokerClient`: Solo se encarga de la comunicación con la API
   - Cada clase tiene una única razón para cambiar

2. **Open/Closed Principle (OCP)**
   - Las clases están abiertas para extensión pero cerradas para modificación
   - Fácil agregar nuevos atributos o métodos sin modificar código existente

3. **Dependency Inversion Principle (DIP)**
   - El cliente recibe la API key como parámetro (inyección de dependencias)
   - No depende de implementaciones concretas

### Estructura del Proyecto

```
easy_broker_challenge/
├── property.rb              # Modelo de dominio: representa una propiedad
├── easy_broker_client.rb    # Cliente HTTP: maneja comunicación con API
├── test_easy_broker.rb      # Suite de tests unitarios e integración
├── main.rb                  # Script principal: punto de entrada
└── README.md                # Documentación del proyecto
```

## 🔧 Requisitos Técnicos

- **Ruby**: 2.6.10 o superior
- **Gemas**: Solo usa librerías estándar de Ruby
  - `net/http`: Para peticiones HTTP
  - `json`: Para parsear respuestas JSON
  - `minitest`: Para tests unitarios (incluido en Ruby)

### Opcional (para tests más legibles)
```bash
gem install minitest-reporters
```

## 🚀 Instalación y Uso

### 1. Clonar o descargar el proyecto

```bash
cd easy_broker_challenge
```

### 2. Verificar versión de Ruby

```bash
ruby --version
# Debe ser 2.6.10 o superior
```

### 3. Ejecutar el programa principal

```bash
ruby main.rb
```

Esto obtendrá todas las propiedades de la API y mostrará sus títulos en consola.

### 4. Ejecutar los tests

```bash
# Ejecutar todos los tests
ruby test_easy_broker.rb

# O con verbose para más detalles
ruby test_easy_broker.rb -v
```

## 📊 Ejemplo de Salida

```
================================================================================
  EASYBROKER CHALLENGE - LISTADO DE PROPIEDADES
================================================================================

🔄 Conectando con la API de EasyBroker...
⏳ Obteniendo todas las propiedades (esto puede tardar unos momentos)...

Página 1/5 procesada (20 propiedades)
Página 2/5 procesada (20 propiedades)
...

================================================================================
📊 ESTADÍSTICAS:
   Total de propiedades obtenidas: 95
   Propiedades válidas: 95
   Tipos de operaciones: sale, rent
================================================================================

📋 TÍTULOS DE LAS PROPIEDADES:

   1. Casa en venta en Polanco
   2. Departamento en renta en Condesa
   3. Oficina en venta en Santa Fe
   ...
```

## 🧪 Tests

El proyecto incluye tres tipos de tests:

### Tests Unitarios - Property
- Inicialización con atributos válidos
- Inicialización con hash vacío
- Validación de propiedades requeridas
- Métodos de conversión (`to_s`, `to_h`)

### Tests Unitarios - EasyBrokerClient
- Inicialización correcta del cliente
- Validación de API key requerida
- Validación de constantes definidas

### Tests de Integración
- Consumo real de la API
- Validación de estructura de respuestas
- Paginación y obtención completa de datos

## 🔑 Configuración de API

El proyecto usa las siguientes credenciales de prueba proporcionadas por EasyBroker:

- **Base URL**: `https://api.stagingeb.com/v1`
- **Endpoint**: `/properties`
- **API Key**: `l7u502p8v46ba3ppgvj5y2aad50lb9`
- **Header**: `X-Authorization: {api_key}`

### ⚠️ Rate Limit

La API de EasyBroker tiene un **límite de 20 requests por segundo**. El cliente implementa automáticamente un delay de 60ms entre peticiones para respetar este límite y evitar errores 403 (Forbidden).

**Nota importante:** El ambiente de pruebas puede tener más de 1000 páginas de propiedades, por lo que obtener todas puede tardar varios minutos debido al rate limit. El programa muestra el progreso en consola.

La API key está hardcodeada en `main.rb` para propósitos de demostración. En producción, debería usarse una variable de entorno:

```ruby
# Ejemplo para producción
api_key = ENV['EASYBROKER_API_KEY'] || raise('API_KEY no configurada')
```

## 📖 Documentación del Código

### Clase Property

Modelo de dominio que representa una propiedad inmobiliaria.

**Atributos principales:**
- `public_id`: Identificador único de la propiedad
- `title`: Título descriptivo
- `operations`: Array de operaciones disponibles (venta, renta)
- `bedrooms`, `bathrooms`, `parking_spaces`: Características numéricas
- `location`: Ubicación de la propiedad
- `property_type`: Tipo (casa, departamento, etc.)

**Métodos públicos:**
- `valid?`: Verifica si la propiedad tiene datos mínimos requeridos
- `to_s`: Representación en string
- `to_h`: Conversión a hash

### Clase EasyBrokerClient

Cliente HTTP para consumir la API de EasyBroker.

**Características:**
- Autenticación automática con API key
- Manejo de paginación transparente
- Rate limiting automático (respeta el límite de 20 req/s de la API)
- Timeout configurable (30 segundos)
- Manejo robusto de errores HTTP y JSON
- Conversión automática a objetos `Property`

**Métodos públicos:**
- `fetch_all_properties`: Obtiene todas las propiedades (con paginación automática)
- `fetch_properties_page(page, limit)`: Obtiene una página específica

**Métodos privados:**
- `build_uri`: Construye URI con parámetros
- `build_request`: Configura headers de autenticación
- `execute_request`: Ejecuta petición HTTP con timeout
- `parse_response`: Parsea y valida respuesta JSON

## 🎨 Buenas Prácticas Implementadas

### Código Limpio
- ✅ Nombres descriptivos y claros
- ✅ Métodos cortos y con responsabilidad única
- ✅ Comentarios explicativos (RDoc style)
- ✅ Constantes para valores mágicos
- ✅ DRY (Don't Repeat Yourself)

### Programación Orientada a Objetos
- ✅ Encapsulación con `attr_reader`
- ✅ Separación de responsabilidades
- ✅ Clases cohesivas y de bajo acoplamiento
- ✅ Métodos privados para lógica interna

### Manejo de Errores
- ✅ Validación de parámetros en constructores
- ✅ Rescue de excepciones específicas
- ✅ Mensajes de error descriptivos
- ✅ Propagación adecuada de errores

### Testing
- ✅ Tests unitarios para cada clase
- ✅ Tests de integración con API real
- ✅ Cobertura de casos edge
- ✅ Naming descriptivo de tests

## 🔍 Notas Técnicas

### Decisiones de Diseño

1. **Sin dependencias externas**: Se usa solo la librería estándar de Ruby para facilitar la ejecución y demostrar conocimiento del core.

2. **Inmutabilidad**: Los atributos de `Property` son de solo lectura para prevenir modificaciones accidentales.

3. **Paginación automática**: El cliente maneja la paginación de forma transparente, ocultando la complejidad al usuario.

4. **Feedback en consola**: Durante la obtención de propiedades se muestra el progreso para mejor experiencia de usuario.

5. **Frozen string literal**: Se usa `# frozen_string_literal: true` para mejor performance y prevenir mutaciones de strings.

## 📚 Referencias

- [Documentación API EasyBroker](https://dev.easybroker.com/docs/api-de-easybroker)
- [Ruby Standard Library - Net::HTTP](https://ruby-doc.org/stdlib-2.6.10/libdoc/net/http/rdoc/Net/HTTP.html)
- [Minitest Documentation](https://github.com/seattlerb/minitest)
- [SOLID Principles](https://en.wikipedia.org/wiki/SOLID)

## 👨‍💻 Autor

**Gustavo de Ávila**

Este proyecto fue desarrollado como parte del challenge técnico de EasyBroker, demostrando:
- Capacidad de aprendizaje rápido en nuevos lenguajes
- Aplicación de principios de programación orientada a objetos
- Código limpio y profesional
- Buenas prácticas de documentación y testing

---

**Fecha**: Diciembre 2024  
**Lenguaje**: Ruby 2.6.10  
**Propósito**: Challenge Técnico EasyBroker
