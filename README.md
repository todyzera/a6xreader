# A6X Reader

Leitor PDF para iPad 4 (iPad3,4, A6X) iOS 10.3.x, 32-bit armv7/armv7s.

## Funções
- Abre PDFs da pasta Documentos (iTunes File Sharing / "Abrir com")
- Renderização PDF via CoreGraphics (sem PDFKit)
- Rolagem por páginas, zoom pinça, ir para página
- Anotação: caneta, marca-texto, borracha, desfazer, limpar página
- Cores e espessura
- Palma: modo "1 dedo desenha" + rejeição por raio do toque (`majorRadius`)
- Salva anotações em JSON ao lado do PDF

## Passar PDFs (sem Apple ID)
1. Cabo USB + iTunes no PC.
2. iTunes > ícone do iPad > `Compartilhamento de Arquivos` > `A6X Reader`.
3. Arrasta PDFs para a área "Documentos do A6X Reader".
4. Sync/arrastar conclui; abre o app no iPad.

Alternativa: iTunes > Livros (iBooks). Este app lê da própria pasta Documentos.

## Build (GitHub Actions)
- Push no GitHub.
- Action `build-ipa` gera artefato IPA unsigned/ldid-signed.
- Baixa IPA no PC.

## Instalar (Sideloadly, Windows)
1. Abre Sideloadly.
2. Conecta iPad USB.
3. Seleciona o IPA.
4. Informa Apple ID (usado só para assinatura; 7 dias no plano grátis).
5. Start.
6. iPad: Ajustes > Geral > Gerenciamento de Dispositivo > confiar.

## Instalar (jailbreak h3lix + AppSync)
- Instala AppSync Unified, copia IPA e instala com `appinst`/Filza.

## Nota de palma (iPad4)
iPad4 não tem Apple Pencil nem `UITouchTypeStylus`; caneta capacitiva e dedo são o mesmo tipo de toque.
A rejeição de palma é heurística:
- `Rejeitar palma`: ignora toques com `majorRadius` acima do limiar.
- `1 dedo desenha`: durante traço, só o primeiro dedo desenha; 2 dedos fazem pan/zoom.
Ajuste o limiar conforme sua caneta/mão.
