-- Executar depois de 01-tabelas.sql. Os exemplos podem ser inseridos novamente
-- sem duplicar nem substituir registos existentes.
begin;

insert into public.poy_accounts (id)
values ('9c7705da-dd61-4da6-b5e2-d67067ae6058')
on conflict (id) do nothing;

insert into public.poy_books (id, owner_id, visibility, data)
select book->>'id', (book->>'ownerId')::uuid, book->>'visibility', book
from jsonb_array_elements($books$
[
  {
    "id": "exemplo-elisa",
    "code": "ELISAEX",
    "name": "Elisa e o jardim das quatro estações",
    "subtitle": "Memórias fictícias de um jardim partilhado",
    "category": "Família",
    "visibility": "public",
    "color": "#697658",
    "memories": [
      {
        "id": "elisa-sementes",
        "title": "As sementes na gaveta",
        "author": "Rita",
        "text": "A avó Elisa guardava sementes em envelopes de cartas antigas. Escrevia o mês no canto e, se havia espaço, desenhava a flor que esperava ver."
      },
      {
        "id": "elisa-junho",
        "title": "Um domingo de junho",
        "author": "Rita",
        "text": "Comemos cerejas no degrau da cozinha. No fim, a avó trouxe um balde e regámos as plantas com a água que tinha sobrado da chuva."
      }
    ],
    "ownerId": "9c7705da-dd61-4da6-b5e2-d67067ae6058"
  },
  {
    "id": "exemplo-tomas",
    "code": "TOMASEX",
    "name": "Os passeios de Tomás",
    "subtitle": "Memórias fictícias de amizade junto ao mar",
    "category": "Amigos",
    "visibility": "public",
    "color": "#344d66",
    "memories": [
      {
        "id": "tomas-nevoeiro",
        "title": "O caminho pelo nevoeiro",
        "author": "Inês",
        "text": "Numa manhã fechada, o Tomás levou-nos até à praia pelo som das ondas. Ao chegarmos ao muro, sentámo-nos a ouvir o mar até aparecer o primeiro barco."
      },
      {
        "id": "tomas-postal",
        "title": "O postal sem selo",
        "author": "Inês",
        "text": "O Tomás comprava um postal em cada passeio e escrevia sempre a mesma frase no verso: para nos lembrarmos do caminho de volta."
      }
    ],
    "ownerId": "9c7705da-dd61-4da6-b5e2-d67067ae6058"
  },
  {
    "id": "exemplo-amalia",
    "code": "AMALIAEX",
    "name": "A mercearia da Amália",
    "subtitle": "Memórias fictícias de uma rua de bairro",
    "category": "Comunidade",
    "visibility": "public",
    "color": "#843f36",
    "memories": [
      {
        "id": "amalia-giz",
        "title": "A caixa de giz",
        "author": "Luís",
        "text": "A Amália desenhava os preços no quadro com giz azul. Quando fechava a mercearia, emprestava-nos o giz para fazermos uma pista de berlindes no passeio."
      },
      {
        "id": "amalia-chuva",
        "title": "O dia de chuva",
        "author": "Luís",
        "text": "Numa tarde de chuva, a mercearia encheu-se de gente à espera que passasse. A Amália trouxe dois bancos de madeira e abriu um pacote de bolachas."
      }
    ],
    "ownerId": "9c7705da-dd61-4da6-b5e2-d67067ae6058"
  }
]
$books$::jsonb) as sample(book)
on conflict (id) do nothing;

commit;
