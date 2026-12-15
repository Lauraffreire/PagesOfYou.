-- Para os exemplos já preenchidos com a primeira versão do ficheiro 07.
-- Mantém gostos personalizados, traços já escolhidos e todas as páginas.
WITH exemplos(id, anteriores, gostos, tracos) AS (VALUES
  ('5590ed76-7b20-4603-bd8c-c794329e68ff','Fotografia, Caminhadas, Desenho','Fotografia, Natureza, Artes','Criativa, Curiosa, Espontânea'),
  ('95048596-5a47-482b-bd22-9a558e8fc294','Surf, Caminhadas, Viajar','Desporto, Viagens, Natureza','Aventureira, Divertida, Espontânea'),
  ('e991de24-201a-4a02-9919-bf38c6fad653','Música, Guitarra, Dança','Música, Dança, Artes','Criativa, Divertida, Curiosa'),
  ('34842d49-6e59-4da2-9ab1-955ae5326cbc','Jardinagem, Caminhadas, Leitura','Jardinagem, Natureza, Livros','Carinhosa, Organizada, Reservada'),
  ('d7262fc9-8870-4ade-ad9a-1c3f23d4cea7','Bicicletas, Carpintaria, Ciclismo','Desporto, Artes','Teimosa, Criativa, Reservada'),
  ('188c4892-cdf5-462e-b337-98ce6aade883','Cozinhar, Costura, Música','Culinária, Música, Artes','Carinhosa, Organizada, Divertida'),
  ('c97b7f32-f779-4584-912b-56748bc22e10','Leitura, Desenho, Cinema','Livros, Cinema, Artes','Sonhadora, Curiosa, Reservada'),
  ('poy-exemplo-ines','Cozinhar, Bicicletas, Caminhadas','Culinária, Desporto, Natureza','Carinhosa, Divertida, Aventureira')
), perfis AS (
  SELECT b.id, b.data AS original,
    ((b.data->'discovery') - 'place'::text - 'emotion'::text) ||
    jsonb_build_object(
      'likes', CASE WHEN b.data#>>'{discovery,likes}' = e.anteriores
        THEN e.gostos ELSE b.data#>>'{discovery,likes}' END,
      'traits', coalesce(b.data#>>'{discovery,traits}', e.tracos)
    ) AS perfil
  FROM public.poy_books b JOIN exemplos e ON e.id=b.id
  WHERE b.visibility='public' AND b.data->'discovery' ? 'emotion'
)
UPDATE public.poy_books b
SET data=jsonb_set(b.data,'{discovery}',p.perfil), updated_at=clock_timestamp()
FROM perfis p WHERE b.id=p.id AND b.data=p.original
RETURNING b.data->>'name' AS livro,b.data->'discovery' AS perfil;
