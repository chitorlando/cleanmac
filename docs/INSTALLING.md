# Instalar RocketMac y recibir actualizaciones

RocketMac es gratis y de código abierto. Funciona en macOS 13 Ventura o posterior,
tanto en Mac con Apple silicon como en Mac con Intel. No necesitas Xcode, una
cuenta de GitHub ni una cuenta Apple Developer para instalarla.

## 1. Descargar e instalar

1. Descarga [la última versión de RocketMac.dmg](https://github.com/chitorlando/rocketmac/releases/latest/download/RocketMac.dmg).
   También puedes encontrarla en las [publicaciones de GitHub](https://github.com/chitorlando/rocketmac/releases).
   El archivo de instalación es **RocketMac.dmg**; no necesitas descargar «Source code».
2. Abre el DMG con doble clic.
3. Arrastra **RocketMac** al acceso a **Aplicaciones** que aparece dentro del DMG.
4. Espera a que termine la copia y expulsa el volumen **RocketMac** desde Finder.
5. Abre la carpeta **Aplicaciones** e inicia RocketMac desde allí.

El DMG muestra la dirección del arrastre y recuerda abrir la copia instalada.
La app original sigue visible en la ventana del instalador después de copiarla;
Finder puede terminar tan rápido que no muestre una barra de progreso. Comprueba
el resultado abriendo **Aplicaciones → RocketMac**.

Una vez instalada, puedes borrar el archivo `.dmg` de Descargas. La copia que
usas está en Aplicaciones. No ejecutes la app directamente desde el DMG: ese
volumen es de solo lectura y Sparkle no puede reemplazar esa copia para actualizarla.

## 2. Autorizar la primera apertura

RocketMac se distribuye sin certificado Developer ID ni notarización de Apple.
Está firmada con un certificado propio gratuito, que Apple no emite, por lo que
macOS puede bloquear la primera apertura con un aviso de que no puede verificar
al desarrollador o comprobar la app. Solo tendrás que autorizarla esta vez:
las actualizaciones no repiten este paso.

Si has descargado el archivo del repositorio oficial enlazado arriba:

1. Intenta abrir **RocketMac desde Aplicaciones** y cierra el aviso si aparece.
2. Abre **Ajustes del Sistema → Privacidad y seguridad**.
3. Busca el aviso sobre RocketMac y pulsa **Abrir igualmente**.
4. Confirma la apertura y autentícate si macOS lo solicita.

No necesitas desactivar Gatekeeper ni ejecutar comandos en Terminal.

## 3. Permisos de la app

Puedes abrir RocketMac y revisar sus funciones antes de conceder permisos.
**Acceso total al disco** es opcional: permite analizar carpetas protegidas que,
sin ese permiso, se omiten. macOS también puede pedir acceso a carpetas o
autorización para que Finder mueva una app a la Papelera cuando uses esas funciones.

La lista y finalidad de cada permiso están en [Permisos de macOS](../README.md#permisos-de-macos).

Los permisos que concedas **se conservan al actualizar**: desde la 1.1.1 todas las
versiones están firmadas con el mismo certificado, y macOS reconoce así que sigue
siendo la misma app. Hay una excepción: si tenías la 1.1.0, firmada con el
certificado anterior, macOS te pedirá los permisos **una última vez** después de
actualizar desde ella. Lo mismo ocurre al pasar de CleanMac a RocketMac (consulta
[Si usabas CleanMac](#si-usabas-cleanmac)).

## 4. Esperar avisos de actualizaciones

Sparkle, el actualizador integrado, puede pedirte a partir del segundo inicio
permiso para buscar versiones automáticamente. Acepta si quieres recibir avisos.

Con la búsqueda automática habilitada, RocketMac consulta las publicaciones
aproximadamente **una vez cada 24 horas mientras la app está en ejecución**.
Necesita conexión a internet. Si la app está cerrada, no mantiene un servicio
propio buscando versiones en segundo plano.

No tienes que revisar GitHub, descargar otro DMG ni borrar la app anterior.
El aviso no es inmediato al publicar una versión y no tiene por qué aparecer
en cada arranque. Si todavía no hay una versión más reciente, puedes seguir
usando RocketMac con normalidad.

## 5. Buscar e instalar una actualización ahora

1. Abre la copia de RocketMac instalada en **Aplicaciones**.
2. En la barra de menús de macOS, elige **RocketMac → Buscar actualizaciones…**.
   Si usas la app en inglés, la opción es **Check for Updates…**.
3. Si hay una versión nueva, revisa sus novedades en español o inglés.
4. Acepta descargar e instalar la actualización y espera a que termine.
5. Sparkle verifica la descarga, reemplaza la app y la reinicia. macOS puede
   pedir autorización si es necesaria para modificar la carpeta de instalación.

La instalación automática está **desactivada por defecto**; las preferencias que
elijas en los avisos de Sparkle pueden cambiar ese comportamiento. También puedes
buscar manualmente aunque no hayas aceptado la búsqueda automática.

Las actualizaciones usan una firma criptográfica Ed25519 gratuita para comprobar
su procedencia e integridad. Esa firma es independiente de los certificados de
Apple y no convierte la app en una aplicación notarizada.

## Si usabas CleanMac

RocketMac se llamaba CleanMac hasta la versión 1.0.0. Con el nombre cambió también el
identificador de la app (`io.github.rocketmac`), y Sparkle no puede reemplazar una app
por otra con distinto nombre e identificador. Por eso, en CleanMac, **Buscar
actualizaciones…** anuncia RocketMac sin instalarla: su botón abre la página de la
versión, desde donde la descargas.

1. Descarga RocketMac.dmg e instálala como en el [paso 1](#1-descargar-e-instalar).
   Se instala junto a CleanMac, sin reemplazarla.
2. Abre RocketMac. La primera vez copia tus ajustes de CleanMac: el idioma, los
   efectos de sonido, las carpetas excluidas, el Monitor y la búsqueda de
   actualizaciones. CleanMac conserva los suyos.
3. Concede otra vez **Acceso total al disco** y la **automatización de Finder**:
   macOS los asocia al identificador de la app. La pantalla de bienvenida te guía.
4. Borra CleanMac. Puedes hacerlo con el **Desinstalador** de RocketMac, que la trata
   como cualquier otra app y encuentra también sus restos.

Las siguientes versiones de RocketMac se instalan desde su menú de actualizaciones.

## Si una actualización no aparece

| Situación | Qué hacer |
| --- | --- |
| No aparece ningún aviso | Abre RocketMac y usa **Buscar actualizaciones…** para comprobarlo sin esperar al siguiente ciclo. |
| La app indica que está al día | No hay una versión compatible más reciente anunciada en el canal de actualizaciones. |
| Hay un error de conexión | Comprueba internet y vuelve a intentarlo más tarde. Las funciones locales de RocketMac siguen disponibles. |
| La app está abierta desde el DMG | Ciérrala, cópiala a Aplicaciones, expulsa el DMG y abre la copia instalada. |
| No existe el menú de actualizaciones | Puede ser una copia anterior a Sparkle. Instala manualmente el DMG actual una vez. |
| macOS vuelve a pedir permisos después de actualizar | Es normal una sola vez al actualizar desde la 0.1.0. Concédelos de nuevo en Privacidad y seguridad; las siguientes actualizaciones los conservan. |
| CleanMac anuncia RocketMac pero no la instala | Es lo esperado: descárgala desde la página que abre el aviso y sigue [Si usabas CleanMac](#si-usabas-cleanmac). |

Si usabas una versión anterior a Sparkle, cierra RocketMac y arrastra la nueva copia
del DMG a Aplicaciones, aceptando reemplazar la anterior cuando Finder lo pregunte.
Las siguientes versiones podrán instalarse desde el menú de actualizaciones.

Para compilar o publicar versiones del proyecto, consulta la
[guía para mantenedores](RELEASING.md).
