// Miyabi's own words. English is the key and the default: it suits the bar's
// look better. The Portuguese table is kept and one word away.
//   "en"    always English
//   "pt"    always Portuguese
//   "auto"  Portuguese when the desktop runs in it
var LANGUAGE = "en";

var PT = {
// sheets
"Sound": "Som", "OUTPUT": "SAÍDA", "Network": "Rede", "CONNECTION": "CONEXÃO", "Power": "Energia", "BATTERY": "BATERIA",
"Devices": "Dispositivos", "WIRELESS BATTERY": "BATERIA SEM FIO", "Weather": "Clima", "WEATHER": "CLIMA",
"Now playing": "Tocando agora", "MEDIA / EQ": "MÍDIA / EQ", "Calendar": "Calendário", "DATE AND TIME": "DATA E HORA",
"Notifications": "Notificações", "INBOX": "CAIXA DE ENTRADA", "Spaces": "Áreas", "WORKSPACES": "ÁREAS DE TRABALHO",
"SHELL MENU": "MENU DA BARRA", "RYOKU PLUGIN": "PLUGIN DO RYOKU", "PLUGIN VIEW UNAVAILABLE": "PLUGIN INDISPONÍVEL",
"SOUND": "SOM", "Volume, mute": "Volume, mudo", "NETWORK": "REDE", "Connection": "Conexão", "POWER": "ENERGIA", "Battery": "Bateria",
"MEDIA": "MÍDIA", "Playback": "Reprodução", "CALENDAR": "CALENDÁRIO", "Date and time": "Data e hora", "SPACES": "ÁREAS",
"Recording": "Gravando", "Stay awake": "Manter ativo",
"MUTED": "NO MUDO", "Muted": "Mudo", "MUTE": "MUDO", "UNMUTE": "ATIVAR SOM",
"ACTIVE CONNECTION": "CONEXÃO ATIVA", "No active connection.": "Nenhuma conexão ativa.",
"ADDRESS": "ENDEREÇO", "ROUTER": "ROTEADOR", "CABLE": "CABO", "QUALITY": "QUALIDADE", "INTERNET": "INTERNET", "DELAY": "ATRASO", "JITTER": "OSCILAÇÃO", "LOSS": "PERDA",
"Measuring…": "Medindo…", "Steady, good for calls": "Estável, boa para chamadas", "Unstable": "Instável",
"Unstable at home, before the provider": "Instável em casa, antes do provedor", "Unstable outside, home is fine": "Instável lá fora, em casa está bem",
"The router answers, the internet does not": "O roteador responde, a internet não", "No answer from the router or the internet": "Sem resposta do roteador nem da internet",
"CHECKING…": "CONFERINDO…", "FROM THE ROUTER": "DO ROTEADOR", "YOUR OWN": "PERSONALIZADO", "ENCRYPTED": "CRIPTOGRAFADO", "As before": "Como antes",
"RECONNECT": "RECONECTAR", "RECONNECTING…": "RECONECTANDO…", "Could not reconnect.": "Não foi possível reconectar.", "Not changed: the old servers are back.": "Nada mudou: os servidores antigos voltaram.",
"Wired": "Cabo", "Offline": "Sem rede", "REFRESH": "ATUALIZAR", "CHARGING": "CARREGANDO", "AC POWER": "NA TOMADA", "No battery": "Sem bateria",
"LOCAL TIME": "HORA LOCAL", "WAITING": "ESPERANDO", "ALL QUIET": "TUDO CALMO", "CLEAR ALL": "LIMPAR TUDO",
"Nothing waiting for you": "Nada esperando por você", "WORKSPACES ON THIS OUTPUT": "ÁREAS DESTE MONITOR",
"empty": "vazia", "1 window": "1 janela", "windows": "janelas", "System": "Sistema",
"No active window": "Nenhuma janela ativa", "Untitled window": "Janela sem título", "Back": "Voltar",
// media
"NOW PLAYING": "TOCANDO AGORA", "Nothing playing": "Nada tocando", "No media player available": "Nenhum player disponível",
"PREV": "ANTERIOR", "PAUSE": "PAUSAR", "PLAY": "TOCAR", "NEXT": "PRÓXIMA",
"EQUALIZER": "EQUALIZADOR", "Flat": "Plano", "Bass": "Graves", "Treble": "Agudos", "Classic": "Clássico", "Play something and it shows up here": "Toque algo e aparece aqui", "Media": "Mídia", "ON": "LIGADO", "OFF": "DESLIGADO",
// quick settings
"Quick settings": "Ajustes rápidos", "MIYABI · EVERYDAY CONTROLS": "MIYABI · CONTROLES DO DIA A DIA",
"On": "Ligado", "Off": "Desligado", "Live": "Ligado", "MICROPHONE": "MICROFONE", "STAY AWAKE": "MANTER ATIVO", "NIGHT LIGHT": "LUZ NOTURNA",
"SILENCE": "SILENCIAR", "SILENCED": "SILENCIADO", "GAME MODE": "MODO JOGO", "FOCUS": "FOCO", "Paused": "Pausado", "SETTINGS": "AJUSTES", "DISK": "DISCO",
"Nothing to show. Turn controls on under Quick settings in Miyabi's hub.": "Nada para mostrar. Ligue os controles em Ajustes rápidos, nas configurações do Miyabi.",
"POWER MODE": "MODO DE ENERGIA", "Saver": "Econômico", "Balanced": "Equilibrado", "Performance": "Desempenho",
"Quiet and cool": "Silencioso e frio", "Everyday use": "Uso do dia a dia", "Full speed": "Velocidade máxima",
"LOCK": "BLOQUEAR", "SLEEP": "SUSPENDER", "LOG OUT": "SAIR", "RESTART": "REINICIAR", "POWER OFF": "DESLIGAR", "HOLD": "SEGURE",
// devices
"No wireless device found.": "Nenhum dispositivo sem fio encontrado.", "Fully charged": "Carga completa", "Charging": "Carregando",
"No reading": "Sem leitura", "Wireless device": "Dispositivo sem fio", "Low battery": "Bateria fraca", "On battery": "Na bateria",
"2.4 GHz receiver": "Receptor 2.4 GHz", "USB cable": "Cabo USB", "h left": "h restantes", "High": "Alta", "Medium": "Média", "Low": "Baixa",
// weather
"Fetching the weather…": "Buscando o clima…", "FEELS": "SENSAÇÃO", "HUMIDITY": "UMIDADE", "Cloudy": "Nublado", "Clear sky": "Céu limpo", "Clear": "Céu limpo", "Thunder": "Trovoada", "now": "agora", "Fog": "Neblina",
"Thunderstorm": "Trovoada", "Snow": "Neve", "Rain": "Chuva", "Today": "Hoje",
"Mon": "Segunda", "Tue": "Terça", "Wed": "Quarta", "Thu": "Quinta", "Fri": "Sexta", "Sat": "Sábado", "Sun": "Domingo",
"Raining now": "Chovendo agora", "Rain around": "Chuva por volta das", "No rain in the next 12 hours": "Sem chuva nas próximas 12 horas",
// app volume, notifications, seasons
"APPS": "APPS", "Equalizer": "Equalizador", "Not in use": "Sem uso", "AMBIENCE": "AMBIENTE", "STOP ALL": "PARAR TUDO", "Storm": "Tempestade", "Stream": "Riacho", "Waves": "Ondas", "Fireplace": "Lareira", "Wind": "Vento", "Birds": "Pássaros", "Night": "Noite", "The sound could not be played.": "Não foi possível tocar o som.", "Nothing was recorded": "Nada foi gravado", "SPEAK…": "FALE…", "PLAYING": "TOCANDO", "TEST": "TESTAR", "AUDIO": "ÁUDIO", "No app is playing sound": "Nenhum app tocando som",
"SPRING": "PRIMAVERA", "SUMMER": "VERÃO", "AUTUMN": "OUTONO", "WINTER": "INVERNO",
"cherry blossom": "cerejeira", "firefly": "vaga-lume", "maple": "bordo",
// hub: sections
"Appearance": "Aparência", "Geometry": "Geometria", "Profiles": "Perfis", "Modules": "Módulos", "Plugins": "Plugins", "Typography": "Tipografia",
"Progress": "Progresso", "Behaviour": "Comportamento", "Clock & Date": "Relógio e data", "Spacing": "Espaçamento",
"MIYABI / SURFACE": "MIYABI / SUPERFÍCIE", "MIYABI / GEOMETRY": "MIYABI / GEOMETRIA", "MIYABI / PROFILES": "MIYABI / PERFIS", "MIYABI / MODULES": "MIYABI / MÓDULOS",
"MIYABI / TYPE": "MIYABI / LETRAS", "MIYABI / PROGRESS": "MIYABI / PROGRESSO", "MIYABI / BEHAVIOUR": "MIYABI / COMPORTAMENTO", "MIYABI / CLOCK": "MIYABI / RELÓGIO",
"MIYABI / QUICK": "MIYABI / AJUSTES RÁPIDOS", "MIYABI / SPACE": "MIYABI / ESPAÇO",
"Paper, borders, curvature, scale and motion. Miyabi keeps inner controls concentric with the surface instead of mixing unrelated corner radii.": "Papel, bordas, curvas, tamanho e movimento. O Miyabi mantém as curvas de dentro alinhadas com as da barra.",
"Put Miyabi on any screen edge, choose its length and alignment, and turn the side edges into a native vertical rail.": "Coloque o Miyabi em qualquer borda da tela e escolha o comprimento e o alinhamento. Nas laterais ele vira uma barra vertical.",
"Save the complete live Miyabi document as a named profile, then switch designs without losing the one you built before it.": "Salve toda a configuração atual como um perfil com nome e troque de visual sem perder o anterior.",
"Every built-in and Ryoku plugin is a placeable module. On a rail the same lanes become top, middle and bottom.": "Cada item da barra e plugin do Ryoku é um módulo que você pode mover. Na barra vertical, as faixas viram topo, meio e base.",
"Native Ryoku top-bar plugins are first-class Miyabi modules. Enable, place and configure them without leaving Miyabi.": "Plugins de barra do Ryoku funcionam como módulos do Miyabi. Ligue, posicione e configure por aqui.",
"Choose the display, interface, mono and Japanese faces independently, then scale text and iconography without changing bar geometry.": "Escolha separadamente as fontes de título, interface, monoespaçada e japonesa, e ajuste o tamanho de textos e ícones sem mudar a barra.",
"Day or music progress can live on a module, one lane, one island, or the whole strip. Islands never bridge transparent gaps unless you explicitly ask them to.": "O progresso do dia ou da música pode ficar num módulo, numa faixa, numa ilha ou na barra inteira. Entre ilhas, só se você pedir.",
"Choose how Miyabi treats fullscreen windows and whether it reserves compositor space or floats over application geometry.": "Escolha o que o Miyabi faz com janelas em tela cheia e se ele reserva espaço ou fica por cima dos programas.",
"What Miyabi’s clock module shows wherever you place it: the time, the date, and how each is written.": "O que o relógio mostra, em qualquer lugar da barra: a hora, a data e o formato de cada uma.",
"Choose which controls the quick settings menu offers. Open the menu with the movable 設 module on the bar.": "Escolha o que aparece nos ajustes rápidos. Eles abrem pelo 設 na barra.",
"Screen gaps, module rhythm, island padding and the separation between independent surfaces.": "Distância das bordas da tela, espaço entre os módulos e separação entre as ilhas.",
// hub: Miyabi's own pages
"Position": "Posição", "MIYABI / POSITION": "MIYABI / POSIÇÃO", "Fonts": "Fontes", "BASED ON KARUMA, BY": "BASEADO NO KARUMA, DE",
"How the bar looks: size, opacity, shape, borders and motion.": "A aparência da barra: tamanho, opacidade, forma, bordas e movimento.",
"What is on the bar and where. Move a module between lanes, reorder it or hide it.": "O que há na barra e onde. Mova, reordene ou esconda cada módulo.",
"What the quick settings panel shows. It opens from 設 on the bar and with Super+Escape.": "O que aparece nos ajustes rápidos. Eles abrem pelo 設 e com Super+Esc.",
"The time and the date, and how each is written.": "A hora e a data, e o formato de cada uma.",
"Which edge the bar sits on, how long it is and how it lines up.": "Em que borda a barra fica, o comprimento e o alinhamento.",
"The gaps around the bar and the room between modules.": "As distâncias em volta da barra e entre os módulos.",
"The thin line that follows the day or the music.": "A linha fina que acompanha o dia ou a música.",
"What the bar does with fullscreen windows and with the space around it.": "O que a barra faz com a tela cheia e com o espaço em volta.",
"The typefaces, and the size of text and icons.": "As fontes e o tamanho de textos e ícones.",
"Ryoku plugins that can sit on the bar.": "Plugins do Ryoku que podem ficar na barra.",
"Save the whole setup under a name and switch between setups.": "Salve a configuração toda com um nome e troque quando quiser.",
"In the centre lane the clock always holds the exact middle of the screen; the rest hangs off its sides. The palette button changes how a module is framed.": "Na faixa do centro, o relógio fica sempre no meio exato da tela. O botão da paleta muda a moldura do módulo.",
"Miyabi's own arrangement: 設 on the left, the bell, the clock and the weather in the middle, batteries and volume on the right.": "A disposição do Miyabi: 設 à esquerda; sino, relógio e clima no meio; baterias e volume à direita.",
"Miyabi's own size, opacity and rounded floating strip, kanji workspaces, animations on.": "Tamanho, opacidade e forma do Miyabi, áreas em kanji e animações ligadas.",
"The time alone, on a 12-hour clock.": "Só a hora, em 12 horas.", "Miyabi's own gaps: close to the edges of the screen.": "As distâncias do Miyabi: perto das bordas da tela.",
"A control with no hardware behind it, such as Bluetooth without an adapter, stays out on its own. Right-click 設 to come back to this window.": "Um controle sem equipamento, como Bluetooth sem adaptador, some sozinho. O botão direito no 設 traz esta janela de volta.",
"How tall the bar is. A bar on the side has its own width, under Position.": "A altura da barra. Na lateral, a largura fica em Posição.",
"Output level, mute and the device in use.": "Nível, mudo e dispositivo de saída.", "Laptop screens and external monitors that allow it.": "Telas de notebook e monitores externos compatíveis.", "Input level, mute and the device in use.": "Nível, mudo e dispositivo de entrada.",
"Everything as Miyabi was designed.": "Tudo como o Miyabi foi pensado.",
// hub: words
"12-hour": "12 horas", "24-hour": "24 horas", "Accent": "Destaque", "Adapter status": "Estado do adaptador", "Alignment": "Alinhamento", "Animations": "Animações",
"APPLY": "APLICAR", "Automatic": "Automático", "Background opacity": "Opacidade do fundo", "BAR": "BARRA", "BAR SETTINGS": "AJUSTES DA BARRA", "Bar size": "Tamanho da barra",
"Border opacity": "Opacidade da borda", "Border width": "Largura da borda", "Bottom": "Embaixo", "BOTTOM": "BASE", "Centre": "Centro", "CENTRE": "CENTRO", "Centre / Middle": "Centro / Meio",
"CONTROLS": "CONTROLES", "CUSTOM PATTERN": "FORMATO PRÓPRIO", "DATE": "DATA", "Day": "Dia", "DEFAULT": "PADRÃO", "Default": "Padrão", "DELETE": "EXCLUIR", "EDGE": "BORDA", "End": "Fim",
"FAMILIES": "FONTES", "Fill": "Preenchido", "Floating": "Flutuante", "Following": "Seguindo", "FORMAT": "FORMATO", "Fullscreen": "Tela cheia", "GAPS": "DISTÂNCIAS", "Hairline": "Linha fina",
"Hide": "Ocultar", "Icon scale": "Tamanho dos ícones", "Inner curve": "Curva interna", "IN USE": "EM USO", "Island padding": "Respiro das ilhas", "Islands": "Ilhas", "Island separation": "Separação das ilhas",
"Keep visible": "Manter visível", "Lane spread": "Abertura das faixas", "Layout": "Disposição", "Left": "Esquerda", "LEFT": "ESQUERDA", "Left / Top": "Esquerda / Topo", "Length": "Comprimento",
"MIDDLE": "MEIO", "Module": "Módulo", "Module gap": "Espaço entre módulos", "MOTION": "MOVIMENTO", "Music": "Música", "MY PROFILES": "MEUS PERFIS", "None": "Nenhum",
"No saved profiles yet.": "Nenhum perfil salvo ainda.", "OMARCHY COMPATIBILITY": "COMPATIBILIDADE COM OMARCHY", "Opacity": "Opacidade", "OPACITY": "OPACIDADE", "Outer radius": "Curva externa",
"Overlay": "Por cima", "PADDING": "RESPIRO", "Paused on": "Pausado em", "Pill": "Pílula", "Placement": "Posição", "PLANNED": "PLANEJADO", "PRESENTATION": "APRESENTAÇÃO", "Profile name": "Nome do perfil",
"PROFILES": "PERFIS", "Progress source": "Origem do progresso", "Rail width": "Largura da barra vertical", "Reads": "Lê", "Reserve": "Reservar", "RESET": "RESTAURAR", "Restore defaults": "Restaurar o padrão",
"RHYTHM": "RITMO", "Right": "Direita", "RIGHT": "DIREITA", "Right / Bottom": "Direita / Base", "Rounded": "Arredondada", "Ryoku plugin glyph": "Ícone de plugin do Ryoku", "RYOKU PLUGINS": "PLUGINS DO RYOKU",
"SAVE": "SALVAR", "SAVE CURRENT": "SALVAR ATUAL", "SCALE": "TAMANHO", "Screen edge": "Borda da tela", "Shape": "Forma", "Show date": "Mostrar data", "Show time": "Mostrar hora", "SOURCE": "ORIGEM",
"Square": "Reta", "Start": "Início", "Strip": "Faixa", "STRIP": "FAIXA", "Style": "Estilo", "Text scale": "Tamanho do texto", "Thickness": "Espessura", "TIME": "HORA", "Time format": "Formato da hora",
"Top": "Em cima", "TOP": "TOPO", "Track": "Trilha", "UPDATE": "ATUALIZAR", "Whole bar": "Barra inteira", "WINDOWS": "JANELAS", "Window space": "Espaço das janelas", "Workspace style": "Estilo das áreas",
"CREDITS": "CRÉDITOS", "Display / serif": "Título / serifada", "Interface": "Interface", "Monospace": "Monoespaçada", "Japanese / seals": "Japonesa / selos",
// hub: sentences
"0% packs the three lanes together using Island separation; 100% pushes them to the classic outer / centre / outer positions.": "0% junta as três faixas; 100% leva cada uma ao seu lugar: esquerda, centro e direita.",
"A control the machine has no hardware for (brightness on a desktop, Bluetooth with no adapter) is left out of the menu automatically. The 設 button is a module: hide or move it under Modules.": "Um controle sem equipamento no PC (como Bluetooth sem adaptador) some sozinho do menu. O 設 é um módulo: mova ou esconda em Módulos.",
"Add outer space around the three islands.": "Dá espaço em volta das três ilhas.",
"A full-width strip is always square. Turn on Floating to choose.": "Uma barra de ponta a ponta é sempre reta. Ligue Flutuante para escolher.",
"Applies to the running bar at once.": "Muda na barra na hora.",
"A Qt date pattern: d dd ddd dddd for the day, M MM MMM MMMM for the month, yy yyyy for the year. Put | between two parts to stack them on two lines, and wrap any literal letters in 'single quotes'. The strip prints the date in capitals. Clear the field to return to the default.": "Formato de data do Qt: d dd ddd dddd para o dia, M MM MMM MMMM para o mês, yy yyyy para o ano. Use | para quebrar em duas linhas e 'aspas simples' para letras fixas. A barra mostra a data em maiúsculas. Limpe o campo para voltar ao padrão.",
"Attach progress to a module, lane/island, or deliberately span the whole Miyabi surface.": "Coloque o progresso num módulo, numa faixa ou ilha, ou na barra inteira.",
"Automatic keeps progress on the centre island. It never crosses the transparent channels.": "Automático deixa o progresso na ilha do centro, sem passar pelos espaços transparentes.",
"Beside the time, or alone when the time is off. On a very crowded strip the date steps aside first.": "Ao lado da hora, ou sozinha se a hora estiver desligada. Com a barra cheia, a data é a primeira a sair.",
"Changes Miyabi type without changing the surface or icon geometry.": "Muda o tamanho das letras sem mexer na barra nem nos ícones.",
"Choose how progress is drawn. Accent uses the live Ryoku primary colour.": "Escolha como o progresso é desenhado. Destaque usa a cor principal do Ryoku.",
"Every lane is real data now. The clock is no longer a pivot: move it, plugins, media, or anything else between LEFT / CENTRE / RIGHT. The palette button cycles each module through plain, paper, outline, accent and ghost treatments. The seal remains Miyabi's fixed brand anchor.": "Mova qualquer módulo entre ESQUERDA, CENTRO e DIREITA. Na faixa do centro, o relógio fica sempre no meio exato da tela. O botão da paleta alterna o visual de cada módulo.",
"Fades, slides and transitions on the strip, its pop-ups and menus, and this hub. Off makes every change immediate.": "Transições da barra, dos painéis e desta janela. Desligado, tudo muda na hora.",
"Fill from midnight to midnight using the local time.": "Enche da meia-noite à meia-noite, pela hora local.",
"Follow the current track position when the player reports a duration.": "Segue a música atual, quando o player informa a duração.",
"Gap between lanes when Lane spread is packed. Increasing spread progressively opens the layout toward the screen edges.": "Espaço entre as faixas quando estão juntas. Aumentar a abertura leva cada uma para as bordas da tela.",
"Hide Miyabi for fullscreen windows and reserve compositor space for its edge band.": "Ocultar em tela cheia e reservar o espaço da barra.",
"Hide the visible Miyabi surface while the active output is fullscreen. The reserve band stays stable when enabled below.": "Esconde a barra enquanto houver algo em tela cheia. O espaço reservado abaixo não muda.",
"Horizontal renderer on the selected edge.": "Barra horizontal na borda escolhida.",
"How solid the strip's paper is. The ink on it stays fully drawn.": "O quanto o fundo da barra é sólido. Textos e ícones não mudam.",
"How strongly the paper edge is drawn.": "O quanto a borda da barra aparece.",
"Keep Miyabi visible above fullscreen windows.": "Mantém o Miyabi visível por cima da tela cheia.",
"Lift the strip off the screen edges. Off is a full-width bar.": "Solta a barra das bordas da tela. Desligado, ela vai de ponta a ponta.",
"Logical height of Top/Bottom Miyabi. Side rails use their own width control under Geometry.": "Altura da barra em cima ou embaixo. A vertical tem a largura dela em Geometria.",
"Miyabi does not directly execute Omarchy bar-widget QML yet. Nomarchy's ABI injects a shell API, widget registry, app library, bar state and service proxies, so loading those files as ordinary QML would be unsafe and incomplete. The Miyabi layout namespace already reserves omarchy:<id> entries for the adapter without corrupting saved layouts.": "O Miyabi ainda não roda widgets de barra do Omarchy, porque eles dependem de partes que não existem aqui. O espaço para eles já está reservado nas disposições salvas.",
"Native Ryoku top-bar plugin": "Plugin de barra do Ryoku", "No installed plugin currently declares the topbarGlyph host.": "Nenhum plugin instalado tem ícone de barra.",
"No media player found. The line stays empty until something plays.": "Nenhum player encontrado. A linha fica vazia até algo tocar.",
"Normal size, shipped opacity, islands layout, floating rounded shape, kanji workspaces, animations on.": "Tamanho normal, opacidade de fábrica, barra flutuante arredondada, áreas em kanji e animações ligadas.",
"Offer every control.": "Mostrar todos os controles.", "Offsets the automatically concentric module radius. Zero is mathematically matched.": "Ajusta a curva dos módulos. Zero acompanha a curva da barra.",
"One continuous paper strip across the bar.": "Uma faixa contínua.", "Outline thickness for the strip, islands and treated modules.": "Espessura do contorno da barra, das ilhas e dos módulos.",
"Overlay application geometry. Useful for fully floating or auto-managed desktop layouts.": "Fica por cima dos programas. Útil com janelas flutuantes.",
"Paper breathing room around each populated lane in Islands mode.": "Respiro em volta de cada faixa no modo Ilhas.", "Percentage of the usable screen edge occupied by Miyabi.": "Quanto da borda da tela o Miyabi ocupa.",
"Profiles store the entire Miyabi style document: geometry, modules, fonts, progress and future-compatible keys.": "Perfis guardam toda a configuração: geometria, módulos, fontes e progresso.",
"Progress is disabled.": "O progresso está desligado.", "Reserve the Miyabi band so tiled windows never sit underneath it.": "Reserva o espaço da barra, para as janelas não ficarem embaixo dela.",
"Restore the default day-progress treatment.": "Volta ao progresso do dia padrão.", "Restore the shipped three-lane layout and module treatments.": "Volta à disposição e ao visual padrão dos módulos.",
"Return all four gaps to their shipped values.": "Volta as quatro distâncias ao padrão.", "Return font families and independent text/icon scaling to Miyabi defaults.": "Volta as fontes e os tamanhos ao padrão do Miyabi.",
"Return Miyabi to the top edge at full length, centred alignment and classic lane spread.": "Volta o Miyabi para o topo, no comprimento total e centralizado.",
"Rounded surfaces use this radius. Pill still follows half the surface thickness.": "Usado na forma arredondada. A pílula segue metade da altura.",
"Ryoku plugins are native here: their service, glyph, settings and optional panel use Ryoku.PluginKit. Omarchy support will be a real compatibility host, not a pretend Loader that happens to work for one widget and explodes on the next.": "Plugins do Ryoku funcionam aqui de forma nativa, com ícone, ajustes e painel próprios.",
"Scales seals, stamps and iconography independently of text.": "Muda o tamanho de selos e ícones sem mexer no texto.", "Scales the whole strip together: its height, icons, text and spacing.": "Muda tudo junto: altura, ícones, texto e espaços.",
"Space between neighbouring modules inside a lane.": "Espaço entre módulos vizinhos numa faixa.", "Strength of the filled portion and playhead.": "Força da parte preenchida e do marcador.",
"The clock itself. The date can stay on its own.": "O relógio em si. A data pode ficar sozinha.", "The corners of each island.": "Os cantos de cada ilha.", "The ends of the floating strip.": "As pontas da barra flutuante.",
"Thickness of the native Left/Right renderer. Stored even while Miyabi is horizontal.": "Largura da barra na lateral. Fica guardada mesmo com ela na horizontal.",
"this player does not report a track length, so the line stays empty.": "este player não informa a duração, então a linha fica vazia.", "Three separate left, centre and right paper islands.": "Três ilhas separadas: esquerda, centro e direita.",
"Time and date shown, 12-hour clock, the default date pattern.": "Hora e data visíveis, relógio de 12 horas e formato de data padrão.", "Track thickness in logical pixels.": "Espessura da trilha em pixels.",
"Used while the bar floats.": "Usado quando a barra flutua.", "Vertical Rail renderer. Text and plugins stay upright; Miyabi does not rotate a horizontal bar.": "Barra vertical, com textos e plugins sempre em pé.",
"Where a shortened bar sits along its edge.": "Onde uma barra mais curta fica na borda.",
"Clock, titles and media. Empty uses bundled Fraunces.": "Relógio, títulos e mídia. Vazio usa a Fraunces.", "Values and labels. Empty uses bundled Space Grotesk.": "Valores e nomes. Vazio usa a Space Grotesk.",
"Micro labels and tabular text. Empty follows Miyabi's fallback chain.": "Textos pequenos e números. Vazio usa a padrão do Miyabi.", "Kanji marks and seals. Empty uses bundled Yuji Boku.": "Kanji e selos. Vazio usa a Yuji Boku.",
"Between the strip and the top edge of the screen.": "Entre a barra e o topo da tela.", "Between the strip and the windows below it.": "Entre a barra e as janelas embaixo dela.",
"Between the strip and the left edge.": "Entre a barra e a borda esquerda.", "Between the strip and the right edge.": "Entre a barra e a borda direita.",
// hub: modules, controls, styles, presets
"Workspaces": "Áreas de trabalho", "Your workspaces, drawn in the style chosen under Appearance.": "Suas áreas, no estilo escolhido em Aparência.", "Window title": "Título da janela", "The focused app and its title.": "O app em uso e o título dele.",
"Clock": "Relógio", "Time and date. It can live in any lane like every other module.": "Hora e data. No centro, fica no meio exato da tela.", "The sky and the temperature; a click opens the forecast.": "O tempo e a temperatura; o clique abre a previsão.",
"The song, its underline the progress.": "A música, com o progresso embaixo.", "App tray": "Bandeja de apps", "The apps running in the background, always shown.": "Os apps em segundo plano, sempre visíveis.",
"Status": "Estado", "Network, Bluetooth, volume, brightness, battery.": "Rede, Bluetooth, volume, brilho e bateria.", "Indicators": "Indicadores", "Recording and stay-awake stamps.": "Avisos de gravação e de manter ativo.",
"A bell with how many notifications wait.": "Um sino com quantas notificações esperam.", "The 設 button that opens the quick settings menu.": "O 設, que abre os ajustes rápidos.",
"Volume": "Volume", "Output level and mute.": "Nível de saída e mudo.", "Brightness": "Brilho", "Screen backlight. Laptops and other backlit panels only.": "Brilho da tela, incluindo monitores compatíveis.",
"Wi-Fi": "Wi-Fi", "Switch the wireless radio on or off.": "Liga ou desliga o Wi-Fi.", "Bluetooth": "Bluetooth", "Switch the adapter on or off.": "Liga ou desliga o adaptador.", "Microphone": "Microfone", "Mute or unmute the default input.": "Nível e mudo do microfone padrão.",
"Keep the machine from idling or sleeping.": "Impede o PC de bloquear ou dormir.", "Night light": "Luz noturna", "Warmer colours for the evening.": "Cores mais quentes à noite.", "Do not disturb": "Não perturbe", "Hold notifications back.": "Segura as notificações.",
"Game mode": "Modo jogo", "Ryoku's game mode.": "O modo jogo do Ryoku. A barra mostra só o essencial.", "Settings": "Configurações", "The gear at the top; opens Ryoku Settings.": "A engrenagem no topo; abre as configurações do Ryoku.", "A pomodoro: click to start or pause, right click to end.": "Um pomodoro: clique para iniciar ou pausar, botão direito para encerrar.",
"5 HOURS": "5 HORAS", "WEEK": "SEMANA", "Limit reached": "Limite atingido", "Last known": "Último valor", "Runs out": "Acaba", "On pace": "No ritmo",
"Claude usage": "Uso do Claude", "The 5 hour and weekly limits of a Claude plan. Reads them with Claude Code's login; hidden without it.": "Os limites de 5 horas e da semana do plano Claude. Usa o login do Claude Code; some sem ele.",
"System figures": "Números do PC", "Processor, graphics, memory, temperature and disk, as plain numbers.": "Processador, vídeo, memória, temperatura e disco, só em números.",
"Power mode": "Modo de energia", "Saver, balanced or performance.": "Econômico, equilibrado ou desempenho.", "Session buttons": "Botões de sessão", "Lock, sleep, log out, restart and power off. The last three are held to confirm.": "Bloquear, suspender, sair, reiniciar e desligar. Os três últimos precisam ser segurados.",
"Kanji": "Kanji", "Ink numerals on a sliding plate.": "Números em kanji sobre uma placa.", "Numbers": "Números", "Plain 1 2 3 on the same plate.": "1 2 3 na mesma placa.", "Roman": "Romanos", "Serif numerals, Ⅰ Ⅱ Ⅲ.": "Algarismos Ⅰ Ⅱ Ⅲ.",
"Dashes": "Traços", "Minimal bars; the live one stretches.": "Barrinhas; a atual é maior.", "Dots": "Pontos", "Compact pips; the live one is solid.": "Pontinhos; o atual é cheio.",
"Minimal": "Mínimo", "Workspaces, clock, status and quick settings only.": "Só áreas, relógio, estado e ajustes rápidos.", "Now playing shares centre stage with the clock.": "A música divide o centro com o relógio.",
"Dense": "Denso", "A compact continuous strip for small displays.": "Barra compacta para telas pequenas.", "Rail": "Lateral", "A vertical right-edge rail with compact native modules.": "Barra vertical compacta na borda direita.",
"The original Miyabi look on the current feature set.": "O visual original.",
// pop-ups, countdown, capture, holidays
"MUTE": "MUDO", "Updates": "Atualizações", "Timer": "Temporizador", "Focus": "Foco", "Rest": "Pausa", "Long rest": "Pausa longa",
"Time is up": "Tempo esgotado", "Pomodoro finished": "Pomodoro concluído", "Remind me of… (optional)": "Me lembrar de… (opcional)",
"PAUSE": "PAUSAR", "RESUME": "CONTINUAR", "STOP": "PARAR",
"SCREEN": "TELA", "WINDOW": "JANELA", "REGION": "ÁREA", "SOUND": "SOM", "MIC": "MIC", "POINTER": "CURSOR", "WAIT": "ESPERA", "CANCEL": "CANCELAR", "Recording in": "Gravando em",
"PICTURE": "PRINT", "RECORD": "GRAVAR", "TEXT": "TEXTO", "COLOUR": "COR", "Colour picker": "Seletor de cor", "Copied": "Copiada", "The screen could not be read.": "Não foi possível ler a tela.",
"Capture": "Captura", "Picture, recording, text, QR code and colour, off the screen.": "Print, gravação, texto, QR code e cor, direto da tela.",
"No background": "Sem fundo", "The ink goes straight on the wallpaper and turns light or dark to suit it. Shade is left only where it could not be read.": "A tinta vai direto sobre o papel de parede e fica clara ou escura conforme ele. Só sobra sombra onde não daria para ler.",
"Music wave": "Onda da música", "A line of ink that moves under the song's name. Gone in silence, and when the progress line is drawn there.": "Uma linha de tinta que se move sob o nome da música. Some no silêncio e quando a linha de progresso fica ali.",
"New Year's Day": "Ano-Novo", "Carnival": "Carnaval", "Good Friday": "Sexta-feira Santa", "Easter Sunday": "Páscoa", "Tiradentes": "Tiradentes",
"Labour Day": "Dia do Trabalho", "Corpus Christi": "Corpus Christi", "Independence Day": "Independência do Brasil", "Our Lady of Aparecida": "N. Sra. Aparecida",
"All Souls' Day": "Finados", "Republic Proclamation Day": "Proclamação da República", "Black Awareness Day": "Consciência Negra", "Christmas Day": "Natal"
};

function portuguese() {
    if (LANGUAGE !== "auto") return LANGUAGE === "pt";
    return typeof Qt !== "undefined" && String(Qt.locale().name).indexOf("pt") === 0;
}
// Day and month names in the same language as the words around them.
function locale() {
    return Qt.locale(portuguese() ? "pt_BR" : "en_US");
}
function t(text) {
    if (!portuguese()) return text;
    var own = PT[text];
    return own === undefined ? text : own;
}
// For the settings window. Ryoku's controls look every label up in Ryoku's own
// dictionary, which knows only some of them and mixed two languages on a page;
// an invisible mark at the end keeps them as written.
function own(text) {
    return t(text) + "\u200B";
}
if (typeof module !== "undefined" && module.exports) module.exports = { PT: PT, t: t, own: own };
