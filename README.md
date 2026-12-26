# BYTE & FIX

Simulador 2D de oficina de conserto de computadores, feito em Godot 4.8 com GDScript. A interface e os textos do jogo estão em português brasileiro.

## Executar no desktop

1. Instale Godot **4.8.0 Standard** (não a edição .NET).
2. Importe/abra a pasta do projeto pelo Godot.
3. Pressione **F6/F5** ou execute `scenes/Main.tscn` como cena principal.

O projeto continua usando a cena principal configurada em `project.godot`; o preset Web é independente da execução desktop.

## Executar a exportação Web localmente

Instale também os templates de exportação da mesma versão do Godot. Depois:

```sh
mkdir -p build/web
godot --headless --path . --export-release "Web" build/web/index.html
cd build/web
python3 -m http.server 8000
```

Abra <http://localhost:8000/> em um navegador desktop moderno com suporte a WebAssembly e WebGL 2. Não abra o `index.html` diretamente como arquivo: a exportação precisa ser servida por HTTP/HTTPS.

O preset usa o renderer Compatibility/WebGL 2 e exportação Web sem threads. Essa combinação não exige cabeçalhos cross-origin especiais e funciona melhor em hospedagem estática como GitHub Pages. O canvas acompanha o tamanho da janela do navegador. A interface foi projetada para desktop e interação com mouse.

O navegador pode bloquear áudio até a primeira interação do jogador; os efeitos são disparados por cliques. O save usa `user://`, que no navegador é armazenado pelo sistema de arquivos persistente do Godot sobre IndexedDB. A persistência depende das permissões e configurações de privacidade do navegador. As fontes são selecionadas pelo nome no sistema do jogador, então a aparência pode variar entre plataformas.

## Publicar no GitHub Pages

O workflow [pages.yml](.github/workflows/pages.yml) importa o projeto, executa `tests/test_runner.gd`, exporta para `build/web` e publica o artefato do Pages. Pull requests executam validação e exportação, mas não fazem deploy.

1. Crie um repositório **público** chamado `byte-and-fix` e envie o projeto para a branch `main`.
2. No GitHub, abra **Settings → Pages** e escolha **GitHub Actions** como fonte de publicação.
3. Envie as alterações para `main` ou inicie manualmente **Build and deploy BYTE & FIX Web** na aba **Actions**.
4. Consulte o resultado do workflow. Quando terminar com sucesso, o Pages fornecerá a URL.

A URL esperada para o repositório de projeto é:

<https://YOUR_USERNAME.github.io/byte-and-fix/>

Não fixe o domínio do usuário em arquivos do jogo: a exportação usa caminhos relativos e é servida na raiz do artefato do Pages, permitindo que funcione sob o subcaminho `/byte-and-fix/`.

## Verificações antes de divulgar

O workflow valida o import, os testes de gameplay existentes e a criação do artefato Web. Depois do primeiro deploy, abra a URL em Chromium ou Firefox e verifique o console do navegador, carregamento inicial, cliques na bancada, reprodução de efeitos e persistência de save após recarregar. Este checkout ainda precisa de uma execução real do Godot Web export e de uma abertura em navegador para confirmar o resultado final.
