# Ícones do Burrow

Os ícones ficam em `lib/ui/icones.dart`. O app não usa emoji como ícone:
cada aparelho desenha o seu (o Fire Stick tem um conjunto antigo), nenhum
combina com o coelho, e a mistura era o que dava cara de "feito às pressas".

## Como é feito

- **Glifo**: Material Symbols Rounded, que já vem no Flutter. Foi desenhado
  por quem desenha ícone, com peso e cantos iguais em todos. Não há
  dependência nova.
- **Ficha** (`FichaDeIcone`): é a cara do Burrow em volta do glifo. Tem
  forma arredondada, a cor pastel de cada função (`Icone.cor`) e a sombra
  sólida de adesivo que os cards já usam.
- **Categorias** (`IconeDaCategoria`): o banco e o arquivo de texto da troca de catálogo continuam
  gravando emoji. A tela troca os emojis que o seletor oferece pela ficha.
  Um emoji de fora sem par aparece dentro de uma ficha branca.

## Regras (de pesquisa com crianças)

1. **Do lado da criança, só objetos concretos**: lupa, seta, cadeado, bola,
   play. Criança pequena lê o ícone ao pé da letra e não tem o repertório de
   metáforas de adulto (o disquete do "salvar", a engrenagem). Os ícones
   abstratos ficam na área dos pais, sempre com texto ao lado.
2. **Alvo grande**: criança abaixo dos 7 anos erra alvo pequeno muito mais
   que adulto. Tudo o que ela toca tem pelo menos `Escala.alvoDaCrianca`
   (56 dp no celular, crescendo com a tela). No player, o botão de voltar
   tem 64 px e o de tocar/pausar tem 60 px. A barra de tempo tem 52 px de
   área de toque.
3. **Retorno ao toque**: o botão afunda um pouco quando é apertado, para a
   criança ver que acertou.
4. **Para os pais, as convenções de sempre**: eles já conhecem os ícones e
   o texto diz o resto.

Fontes:
- [Woodward et al., CHI 2016: toque de crianças em tela](https://init.cise.ufl.edu/wp-content/uploads/sites/378/2017/05/Woodward-et-al-CHI2016_0.pdf)
- [Anthony et al., IJHCS 2019: complexidade da interface e toque infantil](https://init.cise.ufl.edu/wp-content/uploads/sites/378/2019/03/anthony-et-al-IJHCS2019-MTAGIC-final-preprint.pdf)
- [UMD: precisão de pré-escolares e tamanho do alvo](https://drum.lib.umd.edu/handle/1903/535)
- [Hidden Symbols (UW, 2016): pré-escolares e símbolos de interface](https://faculty.washington.edu/alexisr/HiddenSymbols.pdf)
- [NN/g: cognição infantil e UX](https://www.nngroup.com/articles/kids-cognition/)
- [UXmatters: design para crianças](https://uxmatters.com/mt/archives/2020/01/ux-design-for-kids-key-design-considerations.php)

## Ver todos

```
PREVIA_SAIDA=<pasta> flutter test tool/previa/icones_test.dart
```
