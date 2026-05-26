# QuickQuote AI

"Cotiza trabajos en minutos, no en horas."

Aplicación móvil para generar cotizaciones profesionales de forma rápida y sencilla, usando Flutter para el frontend, Firebase para el backend y Gemini AI para el procesamiento inteligente de imágenes, audio y texto.

## Visión del Producto

QuickQuote AI convierte el caos de las cotizaciones manuales en presupuestos profesionales en minutos, eliminando la fricción entre "un cliente pregunta" y "el negocio responde con una cotización profesional".

## Características Principales

- **Análisis de Imágenes**: Sube una foto y la IA identifica materiales, dimensiones y complejidad
- **Procesamiento de Audio**: Convierte descripciones verbales en estructuras de presupuesto
- **Entrada de Texto**: Opción manual para especificar requerimientos
- **Edición Manual**: Ajusta precios, materiales y tiempos según tu criterio profesional
- **Generación de PDF**: Crea presupuestos profesionales con tu branding
- **Envío Múltiple**: Comparte por WhatsApp, email o descarga
- **Tracking Inteligente**: Monitorea estados de cotización y envía recordatorios
- **Modo Express**: Cotizaciones completas en menos de 30 segundos
- **Sistema de Plantillas**: Guarda trabajos frecuentes para reutilización
- **Multi-usuario**: Gestiona equipos con permisos diferenciados

## Tecnologías Utilizadas

- **Frontend**: Flutter (multiplataforma: iOS, Android, Web)
- **Backend**: Firebase (Auth, Firestore, Storage, Functions, Analytics, Messaging)
- **IA**: Google Gemini API (análisis de imagen, audio y texto)
- **Otros**: 
  - PDF generation (syncfusion_flutter_pdf)
  - Image picker
  - Share plus
  - URL launcher
  - Flutter BLOC para manejo de estado
  - Internacionalización (intl)

## Estructura del Proyecto

```
android/          # Proyecto Android
ios/              # Proyecto iOS
lib/              # Código Dart principal
  ├── main.dart   # Punto de entrada de la aplicación
  └── src/        # Código fuente de la aplicación (por crear)
test/             # Pruebas unitarias y de widget
assets/           # Recursos estáticos (imágenes, íconos, fuentes)
  ├── images/
  ├── icons/
  └── fonts/
```

## Prerrequisitos

1. [Flutter SDK](https://flutter.dev/docs/get-started/install) (versión 3.7.0 o superior)
2. [Android Studio](https://developer.android.com/studio) o [Xcode](https://developer.apple.com/xcode/) para desarrollo móvil
3. Cuenta de [Firebase](https://firebase.google.com/)
4. Acceso a la [API de Google Gemini](https://ai.google.dev/)

## Configuración Inicial

1. **Clonar o crear el proyecto**:
   ```bash
   # Este paso ya está hecho si estás leyendo esto
   ```

2. **Obtener dependencias**:
   ```bash
   flutter pub get
   ```

3. **Configurar Firebase**:
   - Crear un proyecto en Firebase Console
   - Añadir aplicaciones Android e iOS
   - Descargar los archivos de configuración:
     - `google-services.json` para Android (en `android/app/`)
     - `GoogleService-Info.plist` para iOS (en `Runner/`)
   - Habilitar los servicios necesarios:
     - Authentication (Google, Apple, Email/Password, Phone)
     - Cloud Firestore
     - Firebase Storage
     - Firebase Analytics
     - Firebase Cloud Messaging

4. **Configurar Gemini API**:
   - Obtener una API key de [Google AI Studio](https://makersuite.google.com/app/apikey)
   - Añadir la clave a las variables de entorno o a Firebase Functions

5. **Ejecutar la aplicación**:
   ```bash
   flutter run
   ```

## Próximos Pasos de Desarrollo

1. Implementar autenticación con Firebase Auth
2. Crear pantallas de onboarding (tipo de negocio, información del negocio)
3. Desarrollar dashboard principal con estadísticas
4. Implementar flujo de creación de cotizaciones (foto, audio, texto)
5. Integrar Gemini AI para análisis de medios
6. Diseñar sistema de generación de PDFs profesionales
7. Implementar envío por WhatsApp y email
8. Añadir funcionalidad de tracking y recordatorios
9. Desarrollar analíticas y reportes
10. Implementar modo express y sistema de plantillas

## Licencia

Este proyecto está privado y confidencial. Todos los derechos reservados.

## Contacto

Para consultas sobre este proyecto, por favor contactar al equipo de desarrollo.