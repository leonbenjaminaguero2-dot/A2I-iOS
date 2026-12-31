# A2I (prototipo)

A2I es una app iOS experimental para inspeccionar APK y preparar un flujo de portabilidad Android → iOS.

## Estado real de esta primera base
- Interfaz SwiftUI inicial.
- Selector de archivos `.apk`.
- Inspección de estructura ZIP, cantidad de archivos DEX y ABI nativas.
- Explicación honesta de límites y ayuda de instalación.

## Lo que NO hace todavía
No convierte APK a IPA ni ejecuta bytecode Android. La conversión universal no existe: una app iOS necesita código y frameworks compatibles con iOS. Para portar una app habrá que reconstruir/adaptar su código, recursos y dependencias, y compilarla con Xcode en macOS.

## Próximo paso
Crear un proyecto Xcode iOS App llamado `A2I`, añadir los archivos de `A2I/` al target, configurar bundle ID `com.a2i.converter` y añadir ZIPFoundation desde Swift Package Manager:
`https://github.com/weichsel/ZIPFoundation`

Luego compilar para dispositivo iOS. La app resultante se puede empaquetar como IPA sin firmar y volver a firmar con SideStore, usando tu propio Apple ID. La firma no elimina las limitaciones de compatibilidad del APK.
