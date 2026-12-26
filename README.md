# macOS Switcher para KWin

Selector de ventanas para **KDE Plasma 6** inspirado en el estilo de macOS. Muestra una fila horizontal de iconos con selección animada y el título de la ventana activa en el selector. Los iconos provienen de las aplicaciones abiertas y el marco usa el tema de Plasma.

El paquete se recuperó de una instalación de SteamOS con Plasma 6.7.3 en Wayland. Los pasos de instalación se validaron con esa versión de Plasma.

## Instalación

Desde la raíz de este repositorio, ejecuta:

```sh
kpackagetool6 --type KWin/WindowSwitcher --install ./macos_switcher
```

Si ya tienes instalado el mismo paquete, cambia `--install` por `--upgrade`.

1. Abre **Preferencias del sistema → Selector de tareas**. También puedes abrir el panel con `kcmshell6 kcm_kwintabbox`.
2. Elige **macOS Switcher** como visualización y pulsa **Aplicar**.
3. Presiona **Alt+Tab** para avanzar entre ventanas o **Alt+Mayús+Tab** para retroceder.

Para igualar el comportamiento del equipo original, desactiva el resaltado de ventanas en el selector y asigna **Meta+Tab** como atajo adicional si quieres usar la tecla Super.

## Desinstalación

Selecciona primero otro estilo en **Selector de tareas** y luego ejecuta:

```sh
kpackagetool6 --type KWin/WindowSwitcher --remove macos_switcher
```

## Créditos y licencia

El diseño adapta **Big Icons** de KDE Plasma Add-ons. El archivo QML incluye el aviso de copyright de Martin Gräßlin. El código se distribuye bajo la [GPL 2.0 o posterior](LICENSE).

[Selectores de ventanas de KDE Plasma Add-ons](https://invent.kde.org/plasma/kdeplasma-addons/-/tree/master/windowswitchers)
