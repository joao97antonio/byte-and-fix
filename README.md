# BYTE & FIX

Simulador 2D de oficina de conserto de computadores, feito em Godot 4.8 com GDScript. Os textos do jogo estão em português brasileiro. O projeto preserva builds para Linux e Windows e inclui exportação Web para navegadores desktop modernos.

## Executar no desktop

1. Instale Godot **4.8.0 Standard** (não .NET).
2. Importe/abra a pasta do projeto pelo Godot.
3. Pressione **F6/F5** ou execute `scenes/Main.tscn` como cena principal.

## Validar e exportar para Web

Instale os templates de exportação da mesma versão do Godot em **Editor → Manage Export Templates**. O preset Web usa o renderer Compatibility (WebGL 2), WebAssembly e exportação sem threads. Os arquivos publicados são servidos na raiz do artefato Pages, portanto funcionam no subcaminho `/byte-and-fix/` sem URL fixa no jogo.

```sh
godot --headless --editor --path . --import --quit
godot --headless --path . --script res://tests/test_runner.gd
godot --headless --path . --script res://tests/layout_check.gd
mkdir -p web-build
godot --headless --path . --export-release "Web" web-build/index.html
python3 scripts/prepare_web_export.py web-build/index.html
test -s web-build/index.html
find web-build -maxdepth 1 -type f -name '*.wasm' -size +0c | grep -q .
find web-build -maxdepth 1 -type f -name '*.pck' -size +0c | grep -q .
cd web-build
python3 -m http.server 8000
```

Abra <http://localhost:8000/> em Chromium ou Firefox. Não abra `index.html` como arquivo local: o navegador precisa carregar a exportação por HTTP/HTTPS. A página mantém o jogo centralizado horizontal e verticalmente em um fundo grafite, com proporção 16:9 e escala limitada à área disponível. O ajuste é aplicado ao HTML exportado e acompanha redimensionamentos sem alterar a apresentação desktop. A interface foi projetada para mouse; o teclado serve ao foco padrão dos controles, sem atalhos de gameplay dedicados. O navegador pode aguardar a primeira interação antes de tocar efeitos. O save usa `user://` e a persistência Web depende do suporte/armazenamento do navegador.

## Publicação automática no GitHub Pages

O workflow [`.github/workflows/pages.yml`](.github/workflows/pages.yml) importa e valida o projeto, roda as verificações de gameplay e layout, exporta para `web-build/` e publica pelo fluxo oficial do GitHub Pages. Pull requests para `master` validam e exportam sem publicar. Pushes em `master` fazem deploy; também é possível iniciar o workflow manualmente pela aba **Actions**.

Na primeira publicação, configure o repositório `joao97antonio/byte-and-fix` em **Settings → Pages → Build and deployment → Source → GitHub Actions**. Não é necessário configurar domínio ou token adicional. A URL esperada é <https://joao97antonio.github.io/byte-and-fix/>.

O workflow exporta e gera a apresentação centralizada em cada push para `master`. O artefato resultante é enviado ao Pages e publicado pelo deployment oficial do GitHub Actions.

## Estrutura

- `scenes/`: cenas principais e telas.
- `scripts/autoload/`: estado do jogo, dados, clientes, diagnóstico, reparos, economia e progressão.
- `scripts/ui/`: telas e painéis montados em GDScript.
- `scripts/visuals/`: arte procedural em pixel art.
- `data/`: casos, falhas, ferramentas, reparos, peças, clientes e melhorias em JSON.
- `tests/`: verificações headless de gameplay e layout.

O cache do editor e builds locais ficam fora do Git (`.godot/`, `build/` e `web-build/`).
