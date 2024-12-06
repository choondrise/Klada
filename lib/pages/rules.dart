import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:klada/components/background.dart';
import 'package:klada/components/colors.dart';

class RulesPage extends StatefulWidget {

  const RulesPage({super.key});

  @override
  State createState() => _RulesPageState();
}

class _RulesPageState extends State<RulesPage> {

  @override
  Widget build(BuildContext context) {
    const markdownText = '''
1. **Pratiti naše tipove i savjete oko ulaganja**  
  Prije svega najbitnije je da zapamtite da za malenu cijenu dobivate više različitih tipova svakoga dana koji nas mjesečno koštaju nekoliko tisuća eura. Uz same tipove dobivate i objašnjenja rizika i uloga. Iznimno je bitno da slušate što naši tipsteri savjetuju kako biste ostvarili najveći mogući profit.

2. **Kladiti se na stranim kladionicama koje vam mi preporučamo kako bi izbjegli plaćanje poreza**  
  Ono što naglašavamo kroz cijeli svoj rad je obraćanje pažnje na detalje:  
  - U hrvatskim kladionicama čim uplatite tiket plaćate **5% poreza** na uplatu.  
  - Dobivate lošije kvote nego na internacionalnim kladionicama.  
  - Prilikom dobitka plaćate minimalno **10% poreza** na dobitak.  

  Upravo zbog toga, ako hoćete klađenju pristupiti kao profesionalac, morate izbaciti te postotke koje gubite zbog poreza. Stoga mi savjetujemo apsolutno svakom članu da otvori račun u internacionalnim kladionicama koje vam ne uzimaju porez od uplata i dobitaka te maksimizirate svoj profit od početka do kraja oklade.  
  *npr. Bet365 i Marathon Bet*

3. **Disciplina u klađenju**  
  Kao i u svemu, pa tako i u klađenju, potrebna je disciplina i hladna glava. U Kladalyticsu stavljamo fokus na dugoročnu sliku i zaradu. Nismo ovdje da bismo vam dali jedan par i napravili od vas milijunaša; cilj nam je omogućiti svim članovima dodatan i, najvažnije, konstantan izvor mjesečne zarade.  
  Upravo zato koristimo **unit sistem** koji za vas radi menadžment rizika i ne stavlja vas u poziciju da izgubite cijelu banku u jedan dan, već vas navodi ka ispravnom načinu klađenja.

4. **Unit sistem**  
  Ovaj sistem je vrlo jednostavan i efektivan, a funkcionira tako da na početku mjeseca odredite svotu novca s kojom se planirate kladiti kroz cijeli mjesec. Potom se ta svota dijeli na **unite** ili jednostavnije dijelove. Jedan unit je stoti dio vaše banke.
  - Primjerice, ako planirate za klađenje izdvojiti **300€ mjesečno** / 100 unita = Unit iznosi **3€**.  

  Na jake oklade ulažete više unita, a na riskantnije manje, sve to kako biste očuvali svoju banku i kladili se sukladno riziku tipova.  

  No, o svemu tome brinemo mi! Naši tipsteri uz svaki tip daju i upute o unitima koje trebate uložiti uz jasno i iscrpno objašnjenje samoga tipa.
''';

    return Scaffold(
      backgroundColor: CustomColors.secondaryColor,
      body: Stack(
        children: [
          const BackgroundImage(),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Markdown(
              data: markdownText,
              styleSheet: MarkdownStyleSheet(
                h1: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                p: const TextStyle(fontSize: 16, color: Colors.white),
                strong: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                listBullet: const TextStyle(color: Colors.white)
              ),
            ),
          ),
        ],
      ),
    );
  }
}
