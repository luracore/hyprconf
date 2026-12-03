# Barra (Quickshell)

A barra é uma instância do Quickshell iniciada pelo `hypr/config/startup.lua`:

```bash
quickshell --path ~/hyprconf/apps/quickbar
```

A mesma instância cuida das notificações e dos painéis (áudio, rede, Bluetooth,
calendário, distro). O lançador (`apps/quicklauncher/`) e a tela de energia
(`apps/quickpowermenu/`) ficam à parte, cada um na sua instância do Quickshell.

## Organização

```text
quickbar/
├── shell.qml                 # uma barra, no monitor escolhido no painel de monitores
├── cava.conf                 # config do cava (visualizador)
├── restart.sh                # mata e sobe a barra de novo (visão geral)
├── config -> ../quickshell-common  # Theme.qml, SmoothScroll.qml, Colors.js,
│                                   # Sizes.js, Typo.js; compartilhado com os apps
└── modules/
    ├── Bar.qml               # a janela da barra: monta os módulos
    ├── ui/                   # peças comuns a todos os módulos
    │   ├── BarButton.qml     # botão padrão ([ícone][valor]) + mapeamento de clique
    │   ├── BarPopup.qml      # janela dos painéis, ancorada no módulo
    │   ├── CommandRunner.qml # roda comandos e devolve código/stdout/stderr
    │   └── Panel*.qml        # moldura e peças dos painéis (Surface, Button, Field,
    │                         # Chips, Switch, Slider, IconButton, Title, Divider, Error)
    │
    ├── DistroButton/         # DistroButton.qml, Overview.qml, Panel.qml, Model.js (fastfetch)
    ├── Workspaces/Workspaces.qml
    ├── Clock/                # Clock.qml, Calendar.qml
    ├── Cava/                 # Cava.qml, Panel.qml (player MPRIS), Visualizer.qml
    ├── Tray/                 # Tray.qml, TrayMenu.qml
    ├── Network/              # Network.qml, Panel.qml, NetworkService.qml, NetworkConnection.qml
    ├── Bluetooth/            # Bluetooth.qml, Panel.qml
    ├── Devices/              # Devices.qml, Panel.qml, Model.js, collect.sh (USB e bateria)
    ├── Disks/                # Disks.qml, Panel.qml, Model.js, collect.sh (leitura, escrita, temperatura)
    ├── Volume/               # Volume.qml, Panel.qml
    ├── Brightness/           # Brightness.qml, Panel.qml, BrightnessControl.qml, Displays.qml
    ├── System/               # System.qml, Panel.qml (CPU, RAM, temperatura, bateria, perfil)
    └── Notifications/Notifications.qml
```

**Visão geral:** o botão da distro abre a visão geral em tela cheia
(`DistroButton/Overview.qml`), com oito cards em duas fileiras fixas, sem
rolagem de página: informações, monitores, Wi-Fi e calendário em cima; discos,
áudio, Bluetooth e mídia embaixo. O fastfetch fica no card de informações. Ela
usa a mesma instância da barra e fica no
mesmo monitor; fecha com `Esc` ou no botão de fechar. O primeiro monitor e os
dispositivos Bluetooth conectados já abrem expandidos; se um card não couber
na altura da fileira, rola por dentro dele (`PanelSurface.scrollable`). No
cabeçalho, **Reiniciar
barra** roda `restart.sh` (mata e sobe o processo de novo, sem recarregar só o
QML) e **Bar.qml** abre o arquivo no editor (`$EDITOR`/`nvim` no
`$TERMINAL`/`foot`). A tela de energia continua à parte (`SUPER + P`).

**Uma pasta por módulo:** o `Bar.qml` importa cada uma com apelido
(`import "Disks" as DisksMod`) e instancia `DisksMod.Disks {}`. O apelido é o
que permite os nomes genéricos lá dentro (`Panel.qml`, `Model.js`) sem colidir
entre módulos. Dentro do módulo nada disso aparece: `Panel {}` funciona direto.

## Padrões

**Módulo com painel** (Volume, Network, Bluetooth, System, Brightness, Cava,
Clock): o módulo é um `BarButton` que guarda o estado e as
ações; o painel (`Panel.qml`) só
desenha, recebendo o módulo numa propriedade (`net`, `bt`). O painel abre num
`BarPopup` (um `PopupWindow` ancorado no botão), e um `HyprlandFocusGrab` fecha ao clicar
fora (com um `Timer` que tenta de novo, porque o grab às vezes falha na
primeira tentativa) — a `DistroButton` é a exceção e abre a visão geral.

**Clique:** o `BarButton` aceita um mapa por botão e o botão ausente continua no
handler normal (`onClicked`), então dá para adicionar só o direito:

```qml
clicks: ({ right: () => root.toggleMute() })     // função
clicks: ({ middle: ["playerctl", "play-pause"] }) // lista de comando
clicks: ({ right: "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle" })  // sh -c
```

**Modo compacto:** o `Bar.qml` mede o espaço da direita até o relógio; se os
módulos não couberem, liga `compact` nos `BarButton`, que escondem o texto e
ficam só com o ícone.

**Comandos externos:** `CommandRunner.run(args, callback)` roda com
`LC_ALL=C`, para a saída não depender do idioma do sistema.

**Rolagem:** `SmoothScroll` (em `quickshell-common`, disponível pelo
`import qs.config`) padroniza a roda em `Flickable`/`ListView`: anda mais por
entalhe e anima o `contentY`. Basta declarar dentro da lista:

```qml
SmoothScroll { view: list }
```

**Tela cheia** (lançador, tela de energia e visão geral): `PanelWindow` em
camada `Overlay`, com foco de teclado exclusivo enquanto aberta. O blur atrás
vem de uma `layer_rule` em `hypr/config/window-rules.lua` (namespaces
`qs-power`, `qs-launcher` e `qs-overview`).

**Estado salvo:** fica em `state/`, fora do git.

## IPC

Tudo pode ser controlado de fora:

```bash
quickshell ipc --path ~/hyprconf/apps/quickbar show            # lista tudo
quickshell ipc --path ~/hyprconf/apps/quickbar call <alvo> <função> [args]
```

| Alvo | Funções |
| --- | --- |
| `network` | `togglePanel`, `rescan` |
| `bluetooth` | `togglePanel` |
| `media` | `togglePanel`, `playPause`, `next`, `previous` |
| `volume` | `togglePanel`, `up`, `down`, `mute`, `set <0-100>` |
| `brightness` | `togglePanel`, `up`, `down`, `set <0-100>` |
| `system` | `togglePanel` |
| `devices` | `togglePanel` |
| `disks` | `togglePanel` |
| `distro` | `togglePanel`, `refresh` |
| `notifications` | `toggle`, `open`, `close`, `clear`, `toggleDnd` |
| `bar` | `toggleCalendar`, `nextMonth`, `previousMonth`, `selectOffset <dias>` |
| `theme` | `reloadTheme` |

A tela de energia é aberta por `apps/quickpowermenu/toggle.sh`; o IPC
`power toggle/open/close` só existe enquanto ela está aberta:

```bash
quickshell ipc --path ~/hyprconf/apps/quickpowermenu call power toggle
```

Não use `show` nem `hide` como nome de função de IPC: `show` é um
subcomando do próprio `quickshell ipc`, e a chamada não chega na função.

## Cuidados

- **Recarregamento automático:** o Quickshell recarrega a barra quando um
  arquivo dela muda. Às vezes ele trava ao destruir os `Shortcut` dos
  painéis antigos (defeito do Qt/Quickshell) e reabre sozinho. Depois de
  mexer em vários arquivos, o mais limpo é reiniciar a barra:

  ```bash
  ~/hyprconf/apps/quickbar/restart.sh
  ```

  O mesmo script é usado pelo botão **Reiniciar barra** da visão geral.

- **Imports:** o Quickshell só importa arquivos de dentro da pasta da
  instância; o que é compartilhado entra por symlink (`config -> ../quickshell-common`,
  e dentro dele `Colors.js -> themes/Colors.js`).
- **Nomes de propriedade:** nada que comece com `on` + maiúscula (ex.:
  `onPrimary`): o QML trata como handler de sinal.
- **Componentes inline** (`component X: ...`) não enxergam os `id` do arquivo
  de fora; passe o que precisarem por propriedade.
