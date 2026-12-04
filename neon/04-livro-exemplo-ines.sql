-- Livro de exemplo fictício. Executar no SQL Editor do Neon, em production / neondb.
-- A conta dos professores tem de ter iniciado sessão no Pages of You pelo menos uma vez.
-- Revê textos que ainda coincidam com versões anteriores.
-- Acrescenta duas páginas de amigos e um pedido de contribuição sem os duplicar.
do $$
declare
  destino uuid;
  revisoes_amigos jsonb := $revisoes_amigos$
[
  {
    "pageId": "poy-ines-rita",
    "elementId": "amigos-poy-ines-rita-3",
    "old": "Uma vez, no café, a Inês pediu dois galões e uma torrada. Depois cortou a torrada ao meio e deu-me a parte com mais manteiga.",
    "new": "À sexta-feira, quando saíamos do trabalho à mesma hora, eu e a Inês íamos ao café ao pé da paragem."
  },
  {
    "pageId": "poy-ines-rita",
    "elementId": "amigos-poy-ines-rita-4",
    "old": "A mesa do canto ainda é a nossa. Quando a Marta vem comigo, peço a torrada e contamos mais uma história da Inês.",
    "new": "Eu pedia um galão e ela pedia um café. Ficávamos a conversar até chegar o autocarro."
  },
  {
    "pageId": "poy-ines-rita",
    "elementId": "amigos-poy-ines-rita-5",
    "old": "Pedido do costume:\ndois galões e uma torrada.",
    "new": "À sexta, café depois do trabalho."
  },
  {
    "pageId": "poy-ines-diogo",
    "elementId": "amigos-poy-ines-diogo-2",
    "old": "O lado B",
    "new": "A lista do carro"
  },
  {
    "pageId": "poy-ines-diogo",
    "elementId": "amigos-poy-ines-diogo-3",
    "old": "A Inês é a pessoa a quem mando músicas às tantas. Uma vez, gravei uma lista para uma viagem e ela deu-lhe o nome «Para quando nos perdermos».",
    "new": "Eu e a Inês fizemos uma lista de músicas para ouvir no carro. Cada um escolheu cinco."
  },
  {
    "pageId": "poy-ines-diogo",
    "elementId": "amigos-poy-ines-diogo-4",
    "old": "A lista ainda está no meu telemóvel. Quando encontro uma música mesmo à Inês, junto-a lá.",
    "new": "Ela pôs duas dos Da Weasel. Eu acrescentei uma dos Ornatos. Ainda ouço a lista quando conduzo."
  },
  {
    "pageId": "poy-ines-diogo",
    "elementId": "amigos-poy-ines-diogo-5",
    "old": "Para a próxima viagem:\numa música de cada vez.",
    "new": "Cinco músicas de cada um."
  },
  {
    "pageId": "poy-ines-diogo",
    "elementId": "amigos-poy-ines-diogo-2",
    "old": "A lista do carro",
    "new": "Depois do treino"
  },
  {
    "pageId": "poy-ines-diogo",
    "elementId": "amigos-poy-ines-diogo-3",
    "old": "Eu e a Inês fizemos uma lista de músicas para ouvir no carro. Cada um escolheu cinco.",
    "new": "Às quartas, depois do treino, eu e a Inês passávamos sempre pelo supermercado. Ela levava pão para casa e eu comprava qualquer coisa para o jantar."
  },
  {
    "pageId": "poy-ines-diogo",
    "elementId": "amigos-poy-ines-diogo-4",
    "old": "Ela pôs duas dos Da Weasel. Eu acrescentei uma dos Ornatos. Ainda ouço a lista quando conduzo.",
    "new": "Quando não chovia, íamos a pé até à paragem e falávamos do treino. A Inês sabia os horários de cor. Eu tinha sempre de os ver no telemóvel."
  },
  {
    "pageId": "poy-ines-diogo",
    "elementId": "amigos-poy-ines-diogo-5",
    "old": "Cinco músicas de cada um.",
    "new": "Quarta: treino, compras e autocarro."
  },
  {
    "pageId": "poy-ines-pedido-beatriz",
    "elementId": "amigos-poy-ines-beatriz-2",
    "old": "Uma tarde no parque",
    "new": "Na biblioteca"
  },
  {
    "pageId": "poy-ines-pedido-beatriz",
    "elementId": "amigos-poy-ines-beatriz-2",
    "old": "Uma tarde no parque",
    "new": "Na biblioteca"
  },
  {
    "pageId": "poy-ines-pedido-beatriz",
    "elementId": "amigos-poy-ines-beatriz-3",
    "old": "Num sábado combinei dar uma volta no parque com a Inês. A meio, parámos no quiosque para beber café.",
    "new": "Num sábado, fui com a Inês à biblioteca. Ela escolheu um policial e eu trouxe um livro de receitas."
  },
  {
    "pageId": "poy-ines-pedido-beatriz",
    "elementId": "amigos-poy-ines-beatriz-3",
    "old": "Num sábado combinei dar uma volta no parque com a Inês. A meio, parámos no quiosque para beber café.",
    "new": "Num sábado, fui com a Inês à biblioteca. Ela escolheu um policial e eu trouxe um livro de receitas."
  },
  {
    "pageId": "poy-ines-pedido-beatriz",
    "elementId": "amigos-poy-ines-beatriz-4",
    "old": "Sentámo-nos num banco a conversar sobre o trabalho e a decidir onde íamos almoçar.",
    "new": "No fim, passámos pela papelaria e escolhemos dois cadernos iguais, um azul e outro verde."
  },
  {
    "pageId": "poy-ines-pedido-beatriz",
    "elementId": "amigos-poy-ines-beatriz-4",
    "old": "Sentámo-nos num banco a conversar sobre o trabalho e a decidir onde íamos almoçar.",
    "new": "No fim, passámos pela papelaria e escolhemos dois cadernos iguais, um azul e outro verde."
  },
  {
    "pageId": "poy-ines-pedido-beatriz",
    "elementId": "amigos-poy-ines-beatriz-5",
    "old": "Café no quiosque do parque.",
    "new": "O meu caderno é o verde."
  },
  {
    "pageId": "poy-ines-pedido-beatriz",
    "elementId": "amigos-poy-ines-beatriz-5",
    "old": "Café no quiosque do parque.",
    "new": "O meu caderno é o verde."
  },
  {
    "pageId": "poy-ines-pedido-beatriz",
    "elementId": "amigos-poy-ines-beatriz-2",
    "old": "Na biblioteca",
    "new": "O mapa da Inês"
  },
  {
    "pageId": "poy-ines-pedido-beatriz",
    "elementId": "amigos-poy-ines-beatriz-3",
    "old": "Num sábado, fui com a Inês à biblioteca. Ela escolheu um policial e eu trouxe um livro de receitas.",
    "new": "A Inês desenhou-me um mapa para eu chegar a casa dela. Em vez do nome da rua, escreveu: «Vira na casa da vizinha que está sempre à janela.»"
  },
  {
    "pageId": "poy-ines-pedido-beatriz",
    "elementId": "amigos-poy-ines-beatriz-4",
    "old": "No fim, passámos pela papelaria e escolhemos dois cadernos iguais, um azul e outro verde.",
    "new": "Quando cheguei à esquina, a vizinha estava mesmo à janela. Virei ali e encontrei logo a casa da Inês."
  },
  {
    "pageId": "poy-ines-pedido-beatriz",
    "elementId": "amigos-poy-ines-beatriz-5",
    "old": "O meu caderno é o verde.",
    "new": "Vira na casa da vizinha que está sempre à janela."
  }
]
$revisoes_amigos$::jsonb;
  pedido_anterior jsonb := $pedido_anterior$
[
  {
    "title": "O mapa da Inês",
    "text": "A Inês desenhou-me um mapa para chegar à sua casa. Em vez dos nomes das ruas, escreveu «vira depois do cão que ladra». Cheguei à primeira.\n\nAinda tenho o mapa dobrado na carteira.",
    "design": {
      "examplePageId": "poy-ines-beatriz",
      "background": "#fff8f1",
      "pattern": "none",
      "elements": [
        {
          "id": "amigos-poy-ines-beatriz-1",
          "type": "text",
          "x": 55,
          "y": 48,
          "width": 490,
          "height": 30,
          "rotation": 0,
          "color": "#a13b38",
          "fontSize": 18,
          "align": "left",
          "text": "HISTÓRIAS DE AMIGOS",
          "bold": true
        },
        {
          "id": "amigos-poy-ines-beatriz-2",
          "type": "text",
          "x": 55,
          "y": 90,
          "width": 490,
          "height": 110,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 46,
          "align": "left",
          "text": "Uma tarde no parque",
          "bold": true
        },
        {
          "id": "amigos-poy-ines-beatriz-3",
          "type": "text",
          "x": 55,
          "y": 216,
          "width": 490,
          "height": 147,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 26,
          "align": "left",
          "text": "Num sábado combinei dar uma volta no parque com a Inês. A meio, parámos no quiosque para beber café."
        },
        {
          "id": "amigos-poy-ines-beatriz-4",
          "type": "text",
          "x": 55,
          "y": 372,
          "width": 490,
          "height": 147,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 26,
          "align": "left",
          "text": "Sentámo-nos num banco a conversar sobre o trabalho e a decidir onde íamos almoçar."
        },
        {
          "id": "amigos-poy-ines-beatriz-5",
          "type": "postit",
          "x": 100,
          "y": 552,
          "width": 380,
          "height": 145,
          "rotation": -3,
          "color": "#e9b9b2",
          "fontSize": 23,
          "align": "left",
          "objectStyle": "paper-torn",
          "textColor": "#411b1e",
          "text": "Café no quiosque do parque."
        },
        {
          "id": "amigos-poy-ines-beatriz-6",
          "type": "rectangle",
          "x": 475,
          "y": 715,
          "width": 48,
          "height": 48,
          "rotation": 0,
          "color": "#a13b38",
          "fontSize": 26,
          "align": "left",
          "shape": "arrow",
          "filled": false
        }
      ]
    }
  },
  {
    "title": "Uma tarde no parque",
    "text": "Num sábado combinei dar uma volta no parque com a Inês. A meio, parámos no quiosque para beber café.\n\nSentámo-nos num banco a conversar sobre o trabalho e a decidir onde íamos almoçar.",
    "design": {
      "examplePageId": "poy-ines-beatriz",
      "background": "#fff8f1",
      "pattern": "none",
      "elements": [
        {
          "id": "amigos-poy-ines-beatriz-1",
          "type": "text",
          "x": 55,
          "y": 48,
          "width": 490,
          "height": 30,
          "rotation": 0,
          "color": "#a13b38",
          "fontSize": 18,
          "align": "left",
          "text": "HISTÓRIAS DE AMIGOS",
          "bold": true
        },
        {
          "id": "amigos-poy-ines-beatriz-2",
          "type": "text",
          "x": 55,
          "y": 90,
          "width": 490,
          "height": 110,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 46,
          "align": "left",
          "text": "Na biblioteca",
          "bold": true
        },
        {
          "id": "amigos-poy-ines-beatriz-3",
          "type": "text",
          "x": 55,
          "y": 216,
          "width": 490,
          "height": 147,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 26,
          "align": "left",
          "text": "Num sábado, fui com a Inês à biblioteca. Ela escolheu um policial e eu trouxe um livro de receitas."
        },
        {
          "id": "amigos-poy-ines-beatriz-4",
          "type": "text",
          "x": 55,
          "y": 372,
          "width": 490,
          "height": 147,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 26,
          "align": "left",
          "text": "No fim, passámos pela papelaria e ficámos a escolher cadernos. Comprámos os dois iguais, um azul e outro verde."
        },
        {
          "id": "amigos-poy-ines-beatriz-5",
          "type": "postit",
          "x": 100,
          "y": 552,
          "width": 380,
          "height": 145,
          "rotation": -3,
          "color": "#e9b9b2",
          "fontSize": 23,
          "align": "left",
          "objectStyle": "paper-torn",
          "textColor": "#411b1e",
          "text": "O meu caderno é o verde."
        },
        {
          "id": "amigos-poy-ines-beatriz-6",
          "type": "rectangle",
          "x": 475,
          "y": 715,
          "width": 48,
          "height": 48,
          "rotation": 0,
          "color": "#a13b38",
          "fontSize": 26,
          "align": "left",
          "shape": "arrow",
          "filled": false
        }
      ]
    }
  },
  {
    "title": "Na biblioteca",
    "text": "Num sábado, fui com a Inês à biblioteca. Ela escolheu um policial e eu trouxe um livro de receitas.\n\nNo fim, passámos pela papelaria e escolhemos dois cadernos iguais, um azul e outro verde.",
    "design": {
      "examplePageId": "poy-ines-beatriz",
      "background": "#fff8f1",
      "pattern": "none",
      "elements": [
        {
          "id": "amigos-poy-ines-beatriz-1",
          "type": "text",
          "x": 55,
          "y": 48,
          "width": 490,
          "height": 30,
          "rotation": 0,
          "color": "#a13b38",
          "fontSize": 18,
          "align": "left",
          "text": "HISTÓRIAS DE AMIGOS",
          "bold": true
        },
        {
          "id": "amigos-poy-ines-beatriz-2",
          "type": "text",
          "x": 55,
          "y": 90,
          "width": 490,
          "height": 110,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 46,
          "align": "left",
          "text": "O mapa da Inês",
          "bold": true
        },
        {
          "id": "amigos-poy-ines-beatriz-3",
          "type": "text",
          "x": 55,
          "y": 216,
          "width": 490,
          "height": 147,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 26,
          "align": "left",
          "text": "A Inês desenhou-me um mapa para eu chegar a casa dela. Em vez do nome da rua, escreveu: «Vira na casa da vizinha que está sempre à janela.»"
        },
        {
          "id": "amigos-poy-ines-beatriz-4",
          "type": "text",
          "x": 55,
          "y": 372,
          "width": 490,
          "height": 147,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 26,
          "align": "left",
          "text": "Quando cheguei à esquina, a vizinha estava mesmo à janela. Virei ali e encontrei logo a casa da Inês."
        },
        {
          "id": "amigos-poy-ines-beatriz-5",
          "type": "postit",
          "x": 100,
          "y": 552,
          "width": 380,
          "height": 145,
          "rotation": -3,
          "color": "#e9b9b2",
          "fontSize": 23,
          "align": "left",
          "objectStyle": "paper-torn",
          "textColor": "#411b1e",
          "text": "Vira na casa da vizinha que está sempre à janela."
        },
        {
          "id": "amigos-poy-ines-beatriz-6",
          "type": "rectangle",
          "x": 475,
          "y": 715,
          "width": 48,
          "height": 48,
          "rotation": 0,
          "color": "#a13b38",
          "fontSize": 26,
          "align": "left",
          "shape": "arrow",
          "filled": false
        }
      ]
    }
  }
]
$pedido_anterior$::jsonb;
  pagina_amigo jsonb;
  paginas_amigos jsonb := $amigos$
[
  {
    "examplePageId": "poy-ines-rita",
    "background": "#fff8f1",
    "pattern": "none",
    "elements": [
      {
        "id": "amigos-poy-ines-rita-1",
        "type": "text",
        "x": 55,
        "y": 48,
        "width": 490,
        "height": 30,
        "rotation": 0,
        "color": "#a13b38",
        "fontSize": 18,
        "align": "left",
        "text": "HISTÓRIAS DE AMIGOS",
        "bold": true
      },
      {
        "id": "amigos-poy-ines-rita-2",
        "type": "text",
        "x": 55,
        "y": 90,
        "width": 490,
        "height": 110,
        "rotation": 0,
        "color": "#411b1e",
        "fontSize": 46,
        "align": "left",
        "text": "A nossa mesa",
        "bold": true
      },
      {
        "id": "amigos-poy-ines-rita-3",
        "type": "text",
        "x": 55,
        "y": 216,
        "width": 490,
        "height": 147,
        "rotation": 0,
        "color": "#411b1e",
        "fontSize": 26,
        "align": "left",
        "text": "À sexta-feira, quando saíamos do trabalho à mesma hora, eu e a Inês íamos ao café ao pé da paragem."
      },
      {
        "id": "amigos-poy-ines-rita-4",
        "type": "text",
        "x": 55,
        "y": 372,
        "width": 490,
        "height": 147,
        "rotation": 0,
        "color": "#411b1e",
        "fontSize": 26,
        "align": "left",
        "text": "Eu pedia um galão e ela pedia um café. Ficávamos a conversar até chegar o autocarro."
      },
      {
        "id": "amigos-poy-ines-rita-5",
        "type": "postit",
        "x": 100,
        "y": 552,
        "width": 380,
        "height": 145,
        "rotation": -3,
        "color": "#e9b9b2",
        "fontSize": 23,
        "align": "left",
        "objectStyle": "paper-torn",
        "textColor": "#411b1e",
        "text": "À sexta, café depois do trabalho."
      },
      {
        "id": "amigos-poy-ines-rita-6",
        "type": "rectangle",
        "x": 475,
        "y": 715,
        "width": 48,
        "height": 48,
        "rotation": 0,
        "color": "#a13b38",
        "fontSize": 26,
        "align": "left",
        "shape": "heart",
        "filled": false
      },
      {
        "id": "amigos-poy-ines-rita-7",
        "type": "text",
        "x": 55,
        "y": 738,
        "width": 390,
        "height": 36,
        "rotation": 0,
        "color": "#a13b38",
        "fontSize": 22,
        "align": "left",
        "text": "Rita · amiga da Inês",
        "bold": true
      }
    ]
  },
  {
    "examplePageId": "poy-ines-diogo",
    "background": "#f5ded9",
    "pattern": "none",
    "elements": [
      {
        "id": "amigos-poy-ines-diogo-1",
        "type": "text",
        "x": 55,
        "y": 48,
        "width": 490,
        "height": 30,
        "rotation": 0,
        "color": "#a13b38",
        "fontSize": 18,
        "align": "left",
        "text": "HISTÓRIAS DE AMIGOS",
        "bold": true
      },
      {
        "id": "amigos-poy-ines-diogo-2",
        "type": "text",
        "x": 55,
        "y": 90,
        "width": 490,
        "height": 110,
        "rotation": 0,
        "color": "#411b1e",
        "fontSize": 46,
        "align": "left",
        "text": "Depois do treino",
        "bold": true
      },
      {
        "id": "amigos-poy-ines-diogo-3",
        "type": "text",
        "x": 55,
        "y": 216,
        "width": 490,
        "height": 147,
        "rotation": 0,
        "color": "#411b1e",
        "fontSize": 26,
        "align": "left",
        "text": "Às quartas, depois do treino, eu e a Inês passávamos sempre pelo supermercado. Ela levava pão para casa e eu comprava qualquer coisa para o jantar."
      },
      {
        "id": "amigos-poy-ines-diogo-4",
        "type": "text",
        "x": 55,
        "y": 372,
        "width": 490,
        "height": 147,
        "rotation": 0,
        "color": "#411b1e",
        "fontSize": 26,
        "align": "left",
        "text": "Quando não chovia, íamos a pé até à paragem e falávamos do treino. A Inês sabia os horários de cor. Eu tinha sempre de os ver no telemóvel."
      },
      {
        "id": "amigos-poy-ines-diogo-5",
        "type": "postit",
        "x": 100,
        "y": 552,
        "width": 380,
        "height": 145,
        "rotation": -3,
        "color": "#e9b9b2",
        "fontSize": 23,
        "align": "left",
        "objectStyle": "paper-torn",
        "textColor": "#411b1e",
        "text": "Quarta: treino, compras e autocarro."
      },
      {
        "id": "amigos-poy-ines-diogo-6",
        "type": "rectangle",
        "x": 475,
        "y": 715,
        "width": 48,
        "height": 48,
        "rotation": 0,
        "color": "#a13b38",
        "fontSize": 26,
        "align": "left",
        "shape": "sparkle",
        "filled": false
      },
      {
        "id": "amigos-poy-ines-diogo-7",
        "type": "text",
        "x": 55,
        "y": 738,
        "width": 390,
        "height": 36,
        "rotation": 0,
        "color": "#a13b38",
        "fontSize": 22,
        "align": "left",
        "text": "Diogo · amigo da Inês",
        "bold": true
      }
    ]
  }
]
$amigos$::jsonb;
  pedido jsonb := $pedido$
{
  "id": "poy-ines-pedido-beatriz",
  "bookId": "poy-exemplo-ines",
  "senderId": "9d88af67-a500-4c69-8c43-610d23df6a4e",
  "author": "Beatriz · amiga da Inês",
  "title": "O mapa da Inês",
  "text": "A Inês desenhou-me um mapa para eu chegar a casa dela. Em vez do nome da rua, escreveu: «Vira na casa da vizinha que está sempre à janela.»\n\nQuando cheguei à esquina, a vizinha estava mesmo à janela. Virei ali e encontrei logo a casa da Inês.",
  "design": {
    "examplePageId": "poy-ines-beatriz",
    "background": "#fff8f1",
    "pattern": "none",
    "elements": [
      {
        "id": "amigos-poy-ines-beatriz-1",
        "type": "text",
        "x": 55,
        "y": 48,
        "width": 490,
        "height": 30,
        "rotation": 0,
        "color": "#a13b38",
        "fontSize": 18,
        "align": "left",
        "text": "HISTÓRIAS DE AMIGOS",
        "bold": true
      },
      {
        "id": "amigos-poy-ines-beatriz-2",
        "type": "text",
        "x": 55,
        "y": 90,
        "width": 490,
        "height": 110,
        "rotation": 0,
        "color": "#411b1e",
        "fontSize": 46,
        "align": "left",
        "text": "O mapa da Inês",
        "bold": true
      },
      {
        "id": "amigos-poy-ines-beatriz-3",
        "type": "text",
        "x": 55,
        "y": 216,
        "width": 490,
        "height": 147,
        "rotation": 0,
        "color": "#411b1e",
        "fontSize": 26,
        "align": "left",
        "text": "A Inês desenhou-me um mapa para eu chegar a casa dela. Em vez do nome da rua, escreveu: «Vira na casa da vizinha que está sempre à janela.»"
      },
      {
        "id": "amigos-poy-ines-beatriz-4",
        "type": "text",
        "x": 55,
        "y": 372,
        "width": 490,
        "height": 147,
        "rotation": 0,
        "color": "#411b1e",
        "fontSize": 26,
        "align": "left",
        "text": "Quando cheguei à esquina, a vizinha estava mesmo à janela. Virei ali e encontrei logo a casa da Inês."
      },
      {
        "id": "amigos-poy-ines-beatriz-5",
        "type": "postit",
        "x": 100,
        "y": 552,
        "width": 380,
        "height": 145,
        "rotation": -3,
        "color": "#e9b9b2",
        "fontSize": 23,
        "align": "left",
        "objectStyle": "paper-torn",
        "textColor": "#411b1e",
        "text": "Vira na casa da vizinha que está sempre à janela."
      },
      {
        "id": "amigos-poy-ines-beatriz-6",
        "type": "rectangle",
        "x": 475,
        "y": 715,
        "width": 48,
        "height": 48,
        "rotation": 0,
        "color": "#a13b38",
        "fontSize": 26,
        "align": "left",
        "shape": "arrow",
        "filled": false
      }
    ]
  }
}
$pedido$::jsonb;
  existente jsonb;
  revisto jsonb;
  alteracao jsonb;
  caminho text[];
  revisoes jsonb := $revisoes$
[
  {
    "path": [
      "subtitle"
    ],
    "old": "Um livro de homenagem a uma irmã desaparecida",
    "new": "Histórias da Inês, contadas pela irmã"
  },
  {
    "path": [
      "coverDesign",
      "elements",
      "1",
      "text"
    ],
    "old": "PAGES OF YOU  /  LIVRO DE EXEMPLO",
    "new": "LIVRO DE EXEMPLO"
  },
  {
    "path": [
      "coverDesign",
      "elements",
      "3",
      "text"
    ],
    "old": "Um livro para lembrar a minha irmã",
    "new": "A minha irmã, em algumas histórias"
  },
  {
    "path": [
      "design",
      "elements",
      "0",
      "text"
    ],
    "old": "PARA A MINHA IRMÃ",
    "new": "A MINHA IRMÃ"
  },
  {
    "path": [
      "design",
      "elements",
      "1",
      "text"
    ],
    "old": "Porque fiz este livro",
    "new": "Olá, sou a Marta"
  },
  {
    "path": [
      "design",
      "elements",
      "2",
      "text"
    ],
    "old": "Desde que desapareceste, Inês, dei por mim a esquecer pormenores que julgava impossíveis de perder. A maneira como dizias «já vou», a tua letra nos frascos da cozinha.",
    "new": "A Inês é a minha irmã. Desde que desapareceu, tenho falado mais dela com a família e com os amigos. Há sempre alguém que se lembra de uma história que eu nunca tinha ouvido."
  },
  {
    "path": [
      "design",
      "elements",
      "3",
      "text"
    ],
    "old": "Comecei este livro para guardar essas coisas. Pedi a quem te conhece que acrescentasse as suas. Queria que, ao abrir estas páginas, alguém pudesse conhecer um bocadinho de ti.",
    "new": "Juntei aqui algumas das minhas favoritas. A Inês ia dizer que exagerei na parte das panquecas. Foram mesmo às duas da manhã."
  },
  {
    "path": [
      "design",
      "elements",
      "4",
      "text"
    ],
    "old": "Marta  ·  Irmã  /  História fictícia",
    "new": "Marta, irmã da Inês · História fictícia"
  },
  {
    "path": [
      "pages",
      "0",
      "elements",
      "0",
      "text"
    ],
    "old": "PARA A MINHA IRMÃ",
    "new": "A MINHA IRMÃ"
  },
  {
    "path": [
      "pages",
      "0",
      "elements",
      "1",
      "text"
    ],
    "old": "Porque fiz este livro",
    "new": "Olá, sou a Marta"
  },
  {
    "path": [
      "pages",
      "0",
      "elements",
      "2",
      "text"
    ],
    "old": "Desde que desapareceste, Inês, dei por mim a esquecer pormenores que julgava impossíveis de perder. A maneira como dizias «já vou», a tua letra nos frascos da cozinha.",
    "new": "A Inês é a minha irmã. Desde que desapareceu, tenho falado mais dela com a família e com os amigos. Há sempre alguém que se lembra de uma história que eu nunca tinha ouvido."
  },
  {
    "path": [
      "pages",
      "0",
      "elements",
      "3",
      "text"
    ],
    "old": "Comecei este livro para guardar essas coisas. Pedi a quem te conhece que acrescentasse as suas. Queria que, ao abrir estas páginas, alguém pudesse conhecer um bocadinho de ti.",
    "new": "Juntei aqui algumas das minhas favoritas. A Inês ia dizer que exagerei na parte das panquecas. Foram mesmo às duas da manhã."
  },
  {
    "path": [
      "pages",
      "0",
      "elements",
      "4",
      "text"
    ],
    "old": "Marta  ·  Irmã  /  História fictícia",
    "new": "Marta, irmã da Inês · História fictícia"
  },
  {
    "path": [
      "pages",
      "1",
      "elements",
      "0",
      "text"
    ],
    "old": "UMA FOTOGRAFIA",
    "new": "DO ÁLBUM LÁ DE CASA"
  },
  {
    "path": [
      "pages",
      "1",
      "elements",
      "1",
      "text"
    ],
    "old": "À janela da cozinha",
    "new": "Na cozinha"
  },
  {
    "path": [
      "pages",
      "1",
      "elements",
      "4",
      "text"
    ],
    "old": "Deixa o livro aberto um pouco para veres o retrato ganhar nitidez.",
    "new": "Deixa o livro aberto uns segundos. A foto vai ficando mais nítida."
  },
  {
    "path": [
      "pages",
      "4",
      "elements",
      "0",
      "text"
    ],
    "old": "UM GESTO QUE FICOU",
    "new": "UMA HISTÓRIA RÁPIDA"
  },
  {
    "path": [
      "pages",
      "4",
      "elements",
      "2",
      "text"
    ],
    "old": "A Inês batia à porta da dona Lurdes quando voltávamos da padaria. Dizia sempre que tinha comprado pão a mais. Um dia reparei que pedia dois pães de propósito.",
    "new": "Ao domingo, a Inês passava pela padaria e levava sempre pão à dona Lurdes. Dizia que tinha comprado a mais. Um dia fui com ela e ouvi-a pedir logo dois pães."
  },
  {
    "path": [
      "pages",
      "4",
      "elements",
      "3",
      "text"
    ],
    "old": "«Para a dona Lurdes»\nEra o que escrevias no saco de papel.",
    "new": "«Para a dona Lurdes»\nEra o que a Inês escrevia no saco."
  },
  {
    "path": [
      "pages",
      "5",
      "elements",
      "0",
      "text"
    ],
    "old": "PARA QUEM A CONHECEU",
    "new": "QUERES ACRESCENTAR UMA?"
  },
  {
    "path": [
      "pages",
      "5",
      "elements",
      "1",
      "text"
    ],
    "old": "O que te lembras da Inês?",
    "new": "Tens uma história da Inês?"
  },
  {
    "path": [
      "pages",
      "5",
      "elements",
      "2",
      "text"
    ],
    "old": "Talvez te lembres de uma frase, de um sítio ou de algo que ela fazia sem dar por isso. Podes escrever, desenhar ou juntar uma fotografia a este livro.",
    "new": "Pode ser uma frase que ela dizia muito, uma fotografia ou uma história que só tu sabes. Também vale um desenho."
  },
  {
    "path": [
      "pages",
      "5",
      "elements",
      "3",
      "text"
    ],
    "old": "Eu comecei com o que me lembrava. Gostava de ler o que ficou contigo.",
    "new": "Eu já contei as minhas. Agora quero ouvir as tuas."
  },
  {
    "path": [
      "subtitle"
    ],
    "old": "Histórias da Inês, contadas pela irmã",
    "new": "Histórias da Inês, que continua desaparecida"
  },
  {
    "path": [
      "design",
      "elements",
      "2",
      "text"
    ],
    "old": "A Inês é a minha irmã. Desde que desapareceu, tenho falado mais dela com a família e com os amigos. Há sempre alguém que se lembra de uma história que eu nunca tinha ouvido.",
    "new": "A Inês é a minha irmã. Continua desaparecida e ainda não sabemos onde está. Cá em casa continuamos a falar dela. Às vezes alguém conta uma história que eu nunca tinha ouvido."
  },
  {
    "path": [
      "design",
      "elements",
      "3",
      "text"
    ],
    "old": "Juntei aqui algumas das minhas favoritas. A Inês ia dizer que exagerei na parte das panquecas. Foram mesmo às duas da manhã.",
    "new": "Juntei aqui algumas das minhas favoritas. A Inês é capaz de dizer que exagerei na parte das panquecas. Foram mesmo às duas da manhã."
  },
  {
    "path": [
      "pages",
      "0",
      "elements",
      "2",
      "text"
    ],
    "old": "A Inês é a minha irmã. Desde que desapareceu, tenho falado mais dela com a família e com os amigos. Há sempre alguém que se lembra de uma história que eu nunca tinha ouvido.",
    "new": "A Inês é a minha irmã. Continua desaparecida e ainda não sabemos onde está. Cá em casa continuamos a falar dela. Às vezes alguém conta uma história que eu nunca tinha ouvido."
  },
  {
    "path": [
      "pages",
      "0",
      "elements",
      "3",
      "text"
    ],
    "old": "Juntei aqui algumas das minhas favoritas. A Inês ia dizer que exagerei na parte das panquecas. Foram mesmo às duas da manhã.",
    "new": "Juntei aqui algumas das minhas favoritas. A Inês é capaz de dizer que exagerei na parte das panquecas. Foram mesmo às duas da manhã."
  },
  {
    "path": [
      "pages",
      "2",
      "elements",
      "1",
      "text"
    ],
    "old": "1. O riso que chegava antes de ti.",
    "new": "1. O teu riso enche a casa."
  },
  {
    "path": [
      "pages",
      "2",
      "elements",
      "2",
      "text"
    ],
    "old": "2. As tangerinas que descascavas para mim.",
    "new": "2. O teu jeito com as tangerinas."
  },
  {
    "path": [
      "pages",
      "2",
      "elements",
      "4",
      "text"
    ],
    "old": "4. O hábito de cantar sem saber a letra.",
    "new": "4. Cantas mesmo sem saber a letra."
  },
  {
    "path": [
      "pages",
      "2",
      "elements",
      "5",
      "text"
    ],
    "old": "5. As flores que trazias do caminho.",
    "new": "5. Tens sempre olho para as flores."
  },
  {
    "path": [
      "pages",
      "2",
      "elements",
      "6",
      "text"
    ],
    "old": "6. A calma com que me ensinaste a nadar.",
    "new": "6. A calma com que me ensinas."
  },
  {
    "path": [
      "pages",
      "2",
      "elements",
      "8",
      "text"
    ],
    "old": "8. O pão que guardavas para a vizinha.",
    "new": "8. Pensas na vizinha quando compras pão."
  },
  {
    "path": [
      "pages",
      "2",
      "elements",
      "9",
      "text"
    ],
    "old": "9. A forma como me ouvias até ao fim.",
    "new": "9. Ouves-me sempre até ao fim."
  },
  {
    "path": [
      "pages",
      "2",
      "elements",
      "10",
      "text"
    ],
    "old": "10. A maneira como me apertavas a mão.",
    "new": "10. O teu aperto de mão."
  },
  {
    "path": [
      "pages",
      "4",
      "elements",
      "2",
      "text"
    ],
    "old": "Ao domingo, a Inês passava pela padaria e levava sempre pão à dona Lurdes. Dizia que tinha comprado a mais. Um dia fui com ela e ouvi-a pedir logo dois pães.",
    "new": "Num domingo, fui com a Inês à padaria. Ouvi-a pedir dois pães. Depois bateu à porta da dona Lurdes e, quando lhe deu um deles, disse que tinha comprado a mais."
  },
  {
    "path": [
      "pages",
      "4",
      "elements",
      "3",
      "text"
    ],
    "old": "«Para a dona Lurdes»\nEra o que a Inês escrevia no saco.",
    "new": "«Para a dona Lurdes»\nFoi o que a Inês escreveu no saco."
  },
  {
    "path": [
      "pages",
      "5",
      "elements",
      "2",
      "text"
    ],
    "old": "Pode ser uma frase que ela dizia muito, uma fotografia ou uma história que só tu sabes. Também vale um desenho.",
    "new": "Pode ser uma frase que reconheces logo como dela, uma fotografia ou uma história que só tu sabes. Também vale um desenho."
  },
  {
    "path": [
      "design",
      "elements",
      "3",
      "text"
    ],
    "old": "Juntei aqui algumas das minhas favoritas. A Inês é capaz de dizer que exagerei na parte das panquecas. Foram mesmo às duas da manhã.",
    "new": "Deixo aqui algumas coisas de que me lembro: almoços em casa da avó, idas ao supermercado e conversas enquanto fazíamos o jantar."
  },
  {
    "path": [
      "pages",
      "0",
      "elements",
      "3",
      "text"
    ],
    "old": "Juntei aqui algumas das minhas favoritas. A Inês é capaz de dizer que exagerei na parte das panquecas. Foram mesmo às duas da manhã.",
    "new": "Deixo aqui algumas coisas de que me lembro: almoços em casa da avó, idas ao supermercado e conversas enquanto fazíamos o jantar."
  },
  {
    "path": [
      "pages",
      "2",
      "elements",
      "1",
      "text"
    ],
    "old": "1. O teu riso enche a casa.",
    "new": "1. A tua gargalhada."
  },
  {
    "path": [
      "pages",
      "2",
      "elements",
      "2",
      "text"
    ],
    "old": "2. O teu jeito com as tangerinas.",
    "new": "2. Tens sempre uma série para recomendar."
  },
  {
    "path": [
      "pages",
      "2",
      "elements",
      "3",
      "text"
    ],
    "old": "3. A tua letra torta nos frascos.",
    "new": "3. Explicas as coisas com calma."
  },
  {
    "path": [
      "pages",
      "2",
      "elements",
      "4",
      "text"
    ],
    "old": "4. Cantas mesmo sem saber a letra.",
    "new": "4. Fazes um ótimo bolo de iogurte."
  },
  {
    "path": [
      "pages",
      "2",
      "elements",
      "5",
      "text"
    ],
    "old": "5. Tens sempre olho para as flores.",
    "new": "5. Lembras-te dos aniversários."
  },
  {
    "path": [
      "pages",
      "2",
      "elements",
      "6",
      "text"
    ],
    "old": "6. A calma com que me ensinas.",
    "new": "6. A paciência que tens com a avó."
  },
  {
    "path": [
      "pages",
      "2",
      "elements",
      "7",
      "text"
    ],
    "old": "7. O teu casaco vermelho, mesmo em abril.",
    "new": "7. O teu casaco vermelho."
  },
  {
    "path": [
      "pages",
      "2",
      "elements",
      "8",
      "text"
    ],
    "old": "8. Pensas na vizinha quando compras pão.",
    "new": "8. Perguntas sempre se cheguei bem."
  },
  {
    "path": [
      "pages",
      "2",
      "elements",
      "9",
      "text"
    ],
    "old": "9. Ouves-me sempre até ao fim.",
    "new": "9. Ouves-me até ao fim."
  },
  {
    "path": [
      "pages",
      "2",
      "elements",
      "10",
      "text"
    ],
    "old": "10. O teu aperto de mão.",
    "new": "10. É fácil conversar contigo."
  },
  {
    "path": [
      "pages",
      "3",
      "elements",
      "1",
      "text"
    ],
    "old": "1. Aprendemos a andar de bicicleta na rua da avó.",
    "new": "1. Vimos uma série juntas no sofá."
  },
  {
    "path": [
      "pages",
      "3",
      "elements",
      "2",
      "text"
    ],
    "old": "2. Fizemos panquecas às duas da manhã.",
    "new": "2. Fizemos o almoço de domingo com a avó."
  },
  {
    "path": [
      "pages",
      "3",
      "elements",
      "3",
      "text"
    ],
    "old": "3. Perdemos o comboio e fomos comer um gelado.",
    "new": "3. Fomos à feira comprar fruta."
  },
  {
    "path": [
      "pages",
      "3",
      "elements",
      "4",
      "text"
    ],
    "old": "4. Pintámos a varanda. Ficou mais tinta em nós.",
    "new": "4. Passeámos no parque depois do jantar."
  },
  {
    "path": [
      "pages",
      "3",
      "elements",
      "5",
      "text"
    ],
    "old": "5. No primeiro dia de aulas esperaste-me à porta.",
    "new": "5. Fomos comprar o presente da mãe."
  },
  {
    "path": [
      "pages",
      "4",
      "elements",
      "0",
      "text"
    ],
    "old": "UMA HISTÓRIA RÁPIDA",
    "new": "EM CASA DA AVÓ"
  },
  {
    "path": [
      "pages",
      "4",
      "elements",
      "1",
      "text"
    ],
    "old": "O pão de domingo",
    "new": "Almoço de domingo"
  },
  {
    "path": [
      "pages",
      "4",
      "elements",
      "2",
      "text"
    ],
    "old": "Num domingo, fui com a Inês à padaria. Ouvi-a pedir dois pães. Depois bateu à porta da dona Lurdes e, quando lhe deu um deles, disse que tinha comprado a mais.",
    "new": "Num domingo fizemos arroz de frango em casa da avó. Eu pus a mesa e a Inês preparou a salada. Depois ficámos na cozinha a beber café enquanto a avó via o telejornal."
  },
  {
    "path": [
      "pages",
      "4",
      "elements",
      "3",
      "text"
    ],
    "old": "«Para a dona Lurdes»\nFoi o que a Inês escreveu no saco.",
    "new": "A avó pediu-nos a mesma salada no domingo seguinte."
  },
  {
    "path": [
      "pages",
      "5",
      "elements",
      "2",
      "text"
    ],
    "old": "Pode ser uma frase que reconheces logo como dela, uma fotografia ou uma história que só tu sabes. Também vale um desenho.",
    "new": "Podes partilhar uma fotografia ou contar uma coisa que fizeram juntos. Basta escrever umas linhas."
  },
  {
    "path": [
      "pages",
      "5",
      "elements",
      "3",
      "text"
    ],
    "old": "Eu já contei as minhas. Agora quero ouvir as tuas.",
    "new": "Se te apetecer, deixa aqui a tua memória."
  }
]
$revisoes$::jsonb;
  livro jsonb := $livro$
{
  "id": "poy-exemplo-ines",
  "code": "POY-INES",
  "name": "Inês, em pequenos gestos",
  "subtitle": "Histórias da Inês, que continua desaparecida",
  "category": "Família",
  "creatorName": "Marta",
  "relationship": "Irmã",
  "visibility": "private",
  "color": "#680e0e",
  "symbol": "✳",
  "spine": {
    "title": "Inês, em pequenos gestos",
    "fontSize": 28,
    "direction": "down",
    "background": "#680e0e",
    "textColor": "#fff8f1",
    "patternColor": "#f4ad9e",
    "format": "site-double-ends"
  },
  "coverDesign": {
    "background": "#680e0e",
    "pattern": "none",
    "elements": [
      {
        "id": "ines-1",
        "type": "rectangle",
        "x": 31,
        "y": 0,
        "width": 13,
        "height": 840,
        "rotation": 0,
        "color": "#f4ad9e",
        "fontSize": 26,
        "align": "left"
      },
      {
        "id": "ines-2",
        "type": "text",
        "x": 55,
        "y": 40,
        "width": 490,
        "height": 28,
        "rotation": 0,
        "color": "#f4ad9e",
        "fontSize": 18,
        "align": "left",
        "text": "LIVRO DE EXEMPLO",
        "bold": true
      },
      {
        "id": "ines-3",
        "type": "text",
        "x": 55,
        "y": 190,
        "width": 490,
        "height": 355,
        "rotation": 0,
        "color": "#fff8f1",
        "fontSize": 66,
        "align": "left",
        "text": "Inês,\nem pequenos\ngestos",
        "bold": true
      },
      {
        "id": "ines-4",
        "type": "text",
        "x": 58,
        "y": 583,
        "width": 470,
        "height": 72,
        "rotation": 0,
        "color": "#fff8f1",
        "fontSize": 29,
        "align": "left",
        "text": "A minha irmã, em algumas histórias"
      },
      {
        "id": "ines-5",
        "type": "rectangle",
        "x": 452,
        "y": 670,
        "width": 77,
        "height": 77,
        "rotation": 0,
        "color": "#f4ad9e",
        "fontSize": 26,
        "align": "left",
        "shape": "heart",
        "filled": false
      }
    ]
  },
  "design": {
    "background": "#fff8f1",
    "pattern": "none",
    "elements": [
      {
        "id": "ines-6",
        "type": "text",
        "x": 55,
        "y": 40,
        "width": 490,
        "height": 28,
        "rotation": 0,
        "color": "#a13b38",
        "fontSize": 18,
        "align": "left",
        "text": "A MINHA IRMÃ",
        "bold": true
      },
      {
        "id": "ines-7",
        "type": "text",
        "x": 55,
        "y": 78,
        "width": 490,
        "height": 105,
        "rotation": 0,
        "color": "#411b1e",
        "fontSize": 43,
        "align": "left",
        "text": "Olá, sou a Marta",
        "bold": true
      },
      {
        "id": "ines-8",
        "type": "text",
        "x": 55,
        "y": 210,
        "width": 490,
        "height": 235,
        "rotation": 0,
        "color": "#411b1e",
        "fontSize": 26,
        "align": "left",
        "text": "A Inês é a minha irmã. Continua desaparecida e ainda não sabemos onde está. Cá em casa continuamos a falar dela. Às vezes alguém conta uma história que eu nunca tinha ouvido."
      },
      {
        "id": "ines-9",
        "type": "text",
        "x": 55,
        "y": 450,
        "width": 490,
        "height": 250,
        "rotation": 0,
        "color": "#411b1e",
        "fontSize": 26,
        "align": "left",
        "text": "Deixo aqui algumas coisas de que me lembro: almoços em casa da avó, idas ao supermercado e conversas enquanto fazíamos o jantar."
      },
      {
        "id": "ines-10",
        "type": "text",
        "x": 55,
        "y": 744,
        "width": 490,
        "height": 45,
        "rotation": 0,
        "color": "#a13b38",
        "fontSize": 20,
        "align": "left",
        "text": "Marta, irmã da Inês · História fictícia",
        "bold": true
      }
    ]
  },
  "pages": [
    {
      "background": "#fff8f1",
      "pattern": "none",
      "elements": [
        {
          "id": "ines-6",
          "type": "text",
          "x": 55,
          "y": 40,
          "width": 490,
          "height": 28,
          "rotation": 0,
          "color": "#a13b38",
          "fontSize": 18,
          "align": "left",
          "text": "A MINHA IRMÃ",
          "bold": true
        },
        {
          "id": "ines-7",
          "type": "text",
          "x": 55,
          "y": 78,
          "width": 490,
          "height": 105,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 43,
          "align": "left",
          "text": "Olá, sou a Marta",
          "bold": true
        },
        {
          "id": "ines-8",
          "type": "text",
          "x": 55,
          "y": 210,
          "width": 490,
          "height": 235,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 26,
          "align": "left",
          "text": "A Inês é a minha irmã. Continua desaparecida e ainda não sabemos onde está. Cá em casa continuamos a falar dela. Às vezes alguém conta uma história que eu nunca tinha ouvido."
        },
        {
          "id": "ines-9",
          "type": "text",
          "x": 55,
          "y": 450,
          "width": 490,
          "height": 250,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 26,
          "align": "left",
          "text": "Deixo aqui algumas coisas de que me lembro: almoços em casa da avó, idas ao supermercado e conversas enquanto fazíamos o jantar."
        },
        {
          "id": "ines-10",
          "type": "text",
          "x": 55,
          "y": 744,
          "width": 490,
          "height": 45,
          "rotation": 0,
          "color": "#a13b38",
          "fontSize": 20,
          "align": "left",
          "text": "Marta, irmã da Inês · História fictícia",
          "bold": true
        }
      ]
    },
    {
      "background": "#f5ded9",
      "pattern": "none",
      "elements": [
        {
          "id": "ines-11",
          "type": "text",
          "x": 55,
          "y": 40,
          "width": 490,
          "height": 28,
          "rotation": 0,
          "color": "#a13b38",
          "fontSize": 18,
          "align": "left",
          "text": "DO ÁLBUM LÁ DE CASA",
          "bold": true
        },
        {
          "id": "ines-12",
          "type": "text",
          "x": 55,
          "y": 78,
          "width": 490,
          "height": 105,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 43,
          "align": "left",
          "text": "Na cozinha",
          "bold": true
        },
        {
          "id": "ines-13",
          "type": "photo",
          "x": 80,
          "y": 185,
          "width": 440,
          "height": 478,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 26,
          "align": "left",
          "src": "data:image/jpeg;base64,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",
          "text": "Retrato fictício da Inês junto à janela da cozinha",
          "readingPortrait": true,
          "zoom": 100,
          "cropX": 50,
          "cropY": 47
        },
        {
          "id": "ines-14",
          "type": "tape",
          "x": 230,
          "y": 163,
          "width": 140,
          "height": 38,
          "rotation": -7,
          "color": "#a13b38",
          "fontSize": 26,
          "align": "left",
          "objectStyle": "tape-stripe"
        },
        {
          "id": "ines-15",
          "type": "text",
          "x": 80,
          "y": 688,
          "width": 440,
          "height": 95,
          "rotation": 0,
          "color": "#a13b38",
          "fontSize": 24,
          "align": "left",
          "text": "Deixa o livro aberto uns segundos. A foto vai ficando mais nítida."
        }
      ]
    },
    {
      "background": "#fff8f1",
      "pattern": "none",
      "elements": [
        {
          "id": "ines-16",
          "type": "text",
          "x": 55,
          "y": 78,
          "width": 490,
          "height": 105,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 43,
          "align": "left",
          "text": "10 coisas que gosto em ti",
          "bold": true
        },
        {
          "id": "ines-17",
          "type": "text",
          "x": 65,
          "y": 205,
          "width": 470,
          "height": 48,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 23,
          "align": "left",
          "text": "1. A tua gargalhada.",
          "templateLine": true
        },
        {
          "id": "ines-18",
          "type": "text",
          "x": 65,
          "y": 255,
          "width": 470,
          "height": 48,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 23,
          "align": "left",
          "text": "2. Tens sempre uma série para recomendar.",
          "templateLine": true
        },
        {
          "id": "ines-19",
          "type": "text",
          "x": 65,
          "y": 305,
          "width": 470,
          "height": 48,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 23,
          "align": "left",
          "text": "3. Explicas as coisas com calma.",
          "templateLine": true
        },
        {
          "id": "ines-20",
          "type": "text",
          "x": 65,
          "y": 355,
          "width": 470,
          "height": 48,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 23,
          "align": "left",
          "text": "4. Fazes um ótimo bolo de iogurte.",
          "templateLine": true
        },
        {
          "id": "ines-21",
          "type": "text",
          "x": 65,
          "y": 405,
          "width": 470,
          "height": 48,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 23,
          "align": "left",
          "text": "5. Lembras-te dos aniversários.",
          "templateLine": true
        },
        {
          "id": "ines-22",
          "type": "text",
          "x": 65,
          "y": 455,
          "width": 470,
          "height": 48,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 23,
          "align": "left",
          "text": "6. A paciência que tens com a avó.",
          "templateLine": true
        },
        {
          "id": "ines-23",
          "type": "text",
          "x": 65,
          "y": 505,
          "width": 470,
          "height": 48,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 23,
          "align": "left",
          "text": "7. O teu casaco vermelho.",
          "templateLine": true
        },
        {
          "id": "ines-24",
          "type": "text",
          "x": 65,
          "y": 555,
          "width": 470,
          "height": 48,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 23,
          "align": "left",
          "text": "8. Perguntas sempre se cheguei bem.",
          "templateLine": true
        },
        {
          "id": "ines-25",
          "type": "text",
          "x": 65,
          "y": 605,
          "width": 470,
          "height": 48,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 23,
          "align": "left",
          "text": "9. Ouves-me até ao fim.",
          "templateLine": true
        },
        {
          "id": "ines-26",
          "type": "text",
          "x": 65,
          "y": 655,
          "width": 470,
          "height": 48,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 23,
          "align": "left",
          "text": "10. É fácil conversar contigo.",
          "templateLine": true
        },
        {
          "id": "ines-27",
          "type": "rectangle",
          "x": 496,
          "y": 751,
          "width": 40,
          "height": 40,
          "rotation": 0,
          "color": "#a13b38",
          "fontSize": 26,
          "align": "left",
          "shape": "heart",
          "filled": false
        }
      ]
    },
    {
      "background": "#fff8f1",
      "pattern": "none",
      "elements": [
        {
          "id": "ines-28",
          "type": "text",
          "x": 55,
          "y": 78,
          "width": 490,
          "height": 105,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 43,
          "align": "left",
          "text": "5 memórias boas contigo",
          "bold": true
        },
        {
          "id": "ines-29",
          "type": "text",
          "x": 65,
          "y": 205,
          "width": 470,
          "height": 65,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 23,
          "align": "left",
          "text": "1. Vimos uma série juntas no sofá.",
          "templateLine": true
        },
        {
          "id": "ines-30",
          "type": "text",
          "x": 65,
          "y": 295,
          "width": 470,
          "height": 65,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 23,
          "align": "left",
          "text": "2. Fizemos o almoço de domingo com a avó.",
          "templateLine": true
        },
        {
          "id": "ines-31",
          "type": "text",
          "x": 65,
          "y": 385,
          "width": 470,
          "height": 65,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 23,
          "align": "left",
          "text": "3. Fomos à feira comprar fruta.",
          "templateLine": true
        },
        {
          "id": "ines-32",
          "type": "text",
          "x": 65,
          "y": 475,
          "width": 470,
          "height": 65,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 23,
          "align": "left",
          "text": "4. Passeámos no parque depois do jantar.",
          "templateLine": true
        },
        {
          "id": "ines-33",
          "type": "text",
          "x": 65,
          "y": 565,
          "width": 470,
          "height": 65,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 23,
          "align": "left",
          "text": "5. Fomos comprar o presente da mãe.",
          "templateLine": true
        },
        {
          "id": "ines-34",
          "type": "rectangle",
          "x": 496,
          "y": 751,
          "width": 40,
          "height": 40,
          "rotation": 0,
          "color": "#a13b38",
          "fontSize": 26,
          "align": "left",
          "shape": "heart",
          "filled": false
        }
      ]
    },
    {
      "background": "#fff8f1",
      "pattern": "dots",
      "elements": [
        {
          "id": "ines-35",
          "type": "text",
          "x": 55,
          "y": 40,
          "width": 490,
          "height": 28,
          "rotation": 0,
          "color": "#a13b38",
          "fontSize": 18,
          "align": "left",
          "text": "EM CASA DA AVÓ",
          "bold": true
        },
        {
          "id": "ines-36",
          "type": "text",
          "x": 55,
          "y": 78,
          "width": 490,
          "height": 105,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 43,
          "align": "left",
          "text": "Almoço de domingo",
          "bold": true
        },
        {
          "id": "ines-37",
          "type": "text",
          "x": 55,
          "y": 203,
          "width": 490,
          "height": 222,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 26,
          "align": "left",
          "text": "Num domingo fizemos arroz de frango em casa da avó. Eu pus a mesa e a Inês preparou a salada. Depois ficámos na cozinha a beber café enquanto a avó via o telejornal."
        },
        {
          "id": "ines-38",
          "type": "postit",
          "x": 90,
          "y": 465,
          "width": 410,
          "height": 222,
          "rotation": -4,
          "color": "#e9b9b2",
          "fontSize": 27,
          "align": "left",
          "objectStyle": "paper-torn",
          "textColor": "#411b1e",
          "text": "A avó pediu-nos a mesma salada no domingo seguinte."
        },
        {
          "id": "ines-39",
          "type": "text",
          "x": 55,
          "y": 747,
          "width": 490,
          "height": 40,
          "rotation": 0,
          "color": "#a13b38",
          "fontSize": 22,
          "align": "left",
          "text": "Marta",
          "bold": true
        }
      ]
    },
    {
      "background": "#f5ded9",
      "pattern": "none",
      "elements": [
        {
          "id": "ines-40",
          "type": "text",
          "x": 55,
          "y": 40,
          "width": 490,
          "height": 28,
          "rotation": 0,
          "color": "#a13b38",
          "fontSize": 18,
          "align": "left",
          "text": "QUERES ACRESCENTAR UMA?",
          "bold": true
        },
        {
          "id": "ines-41",
          "type": "text",
          "x": 55,
          "y": 78,
          "width": 490,
          "height": 105,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 43,
          "align": "left",
          "text": "Tens uma história da Inês?",
          "bold": true
        },
        {
          "id": "ines-42",
          "type": "text",
          "x": 55,
          "y": 225,
          "width": 490,
          "height": 240,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 26,
          "align": "left",
          "text": "Podes partilhar uma fotografia ou contar uma coisa que fizeram juntos. Basta escrever umas linhas."
        },
        {
          "id": "ines-43",
          "type": "text",
          "x": 55,
          "y": 478,
          "width": 490,
          "height": 145,
          "rotation": 0,
          "color": "#411b1e",
          "fontSize": 26,
          "align": "left",
          "text": "Se te apetecer, deixa aqui a tua memória."
        },
        {
          "id": "ines-44",
          "type": "rectangle",
          "x": 260,
          "y": 685,
          "width": 80,
          "height": 80,
          "rotation": 0,
          "color": "#a13b38",
          "fontSize": 26,
          "align": "left",
          "shape": "heart",
          "filled": false
        }
      ]
    }
  ],
  "memories": []
}
$livro$::jsonb;
begin
  select a.id into strict destino
  from public.poy_accounts a
  join neon_auth."user" u on a.auth_subject = u.id::text
  where lower(u.email) = 'projetodeinteracao@gmail.com';

  livro := jsonb_set(livro, '{ownerId}', to_jsonb(destino::text));

  insert into public.poy_books (id, owner_id, visibility, data)
  values (livro->>'id', destino, livro->>'visibility', livro)
  on conflict (id) do nothing;

  select data into existente
  from public.poy_books
  where id = livro->>'id' and owner_id = destino
  for update;

  if existente is null then
    raise exception 'O livro de exemplo pertence a outra conta.';
  end if;

  revisto := existente;
  for pagina_amigo in select value from jsonb_array_elements(paginas_amigos) loop
    if not exists (
      select 1
      from jsonb_array_elements(coalesce(revisto->'pages', '[]'::jsonb)) as pagina
      where pagina->>'examplePageId' = pagina_amigo->>'examplePageId'
    ) then
      revisto := jsonb_set(revisto, '{pages}',
        coalesce(revisto->'pages', '[]'::jsonb) || jsonb_build_array(pagina_amigo));
    end if;
  end loop;

  for alteracao in select value from jsonb_array_elements(revisoes) loop
    caminho := array(select jsonb_array_elements_text(alteracao->'path'));
    if revisto #> caminho = alteracao->'old' then
      revisto := jsonb_set(revisto, caminho, alteracao->'new', false);
    end if;
  end loop;

  for alteracao in select value from jsonb_array_elements(revisoes_amigos) loop
    select array['pages', (pagina.posicao - 1)::text, 'elements',
      (elemento.posicao - 1)::text, 'text'] into caminho
    from jsonb_array_elements(revisto->'pages') with ordinality as pagina(data, posicao)
    cross join lateral jsonb_array_elements(pagina.data->'elements')
      with ordinality as elemento(data, posicao)
    where coalesce(pagina.data->>'sourceMemoryId', pagina.data->>'examplePageId') = alteracao->>'pageId'
      and elemento.data->>'id' = alteracao->>'elementId';
    if revisto #> caminho = alteracao->'old' then
      revisto := jsonb_set(revisto, caminho, alteracao->'new', false);
    end if;
  end loop;

  select array['memories', (memoria.posicao - 1)::text] into caminho
  from jsonb_array_elements(coalesce(revisto->'memories', '[]'::jsonb))
    with ordinality as memoria(data, posicao)
  where memoria.data->>'id' = pedido->>'id'
    and exists (
      select 1 from jsonb_array_elements(pedido_anterior) as anterior(data)
      where jsonb_build_object('title', memoria.data->'title',
        'text', memoria.data->'text', 'design', memoria.data->'design') = anterior.data
    );

  if caminho is not null then
    revisto := jsonb_set(revisto, caminho, (revisto #> caminho) ||
      jsonb_build_object('title', pedido->'title', 'text', pedido->'text', 'design', pedido->'design'), false);
  end if;

  if revisto is distinct from existente then
    update public.poy_books
    set data = revisto, updated_at = clock_timestamp()
    where id = livro->>'id' and owner_id = destino;
  end if;
  -- Remetente fictícia para a demonstração, sem credenciais de acesso.
  insert into public.poy_accounts (id)
  values ((pedido->>'senderId')::uuid)
  on conflict (id) do nothing;

  insert into public.poy_contributions (id, book_id, sender_id, status, data)
  values (pedido->>'id', pedido->>'bookId', (pedido->>'senderId')::uuid, 'pending', pedido)
  on conflict (id) do nothing;

  update public.poy_contributions
  set data = data || jsonb_build_object(
    'title', pedido->'title', 'text', pedido->'text', 'design', pedido->'design')
  where id = pedido->>'id' and book_id = pedido->>'bookId'
    and status in ('pending', 'accepted')
    and exists (
      select 1 from jsonb_array_elements(pedido_anterior) as anterior(data)
      where jsonb_build_object('title', poy_contributions.data->'title',
        'text', poy_contributions.data->'text', 'design', poy_contributions.data->'design') = anterior.data
    );
end $$;

select b.id, b.data->>'name' as livro, b.visibility
from public.poy_books b
join public.poy_accounts a on a.id = b.owner_id
join neon_auth."user" u on u.id::text = a.auth_subject
where b.id = 'poy-exemplo-ines'
  and lower(u.email) = 'projetodeinteracao@gmail.com';
