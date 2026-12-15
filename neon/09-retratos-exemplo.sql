-- Executar depois de 07. Apenas retratos fictícios originais de demonstração.
-- Não altera retratos substituídos, privados ou com uma escolha já registada.
WITH exemplos(livro, elemento, chave, medidas) AS (VALUES
  ('5590ed76-7b20-4603-bd8c-c794329e68ff','demo0-11','v1-130992269b087f1affce1058400da0a4ade3db66275676bf2da7c4011139bb6b','[1.20421,0.99816,0.85397,0.75428,0.67222,0.26153,0.35133,0.2755,0.50696,0.85827,0.45721]'::jsonb),
  ('95048596-5a47-482b-bd22-9a558e8fc294','demo1-11','v1-9d4ccc51b6ece74e8555a33bf66b1a7df40fcfb1111b74163159e4976d64db10','[1.18091,0.99223,0.85411,0.75241,0.6272,0.25951,0.33749,0.27884,0.51861,0.85609,0.42109]'::jsonb),
  ('e991de24-201a-4a02-9919-bf38c6fad653','demo2-11','v1-1d921ebc3214e0fb940613ac5584fd713c89594ea7afa6bbbc2e2924d1b6d9f8','[1.23096,1.01421,0.81788,0.72256,0.69392,0.26026,0.34859,0.27191,0.54349,0.89208,0.44381]'::jsonb),
  ('34842d49-6e59-4da2-9ab1-955ae5326cbc','demo3-11','v1-292ced2f975a3ce6286f2eaa098ea7463b0c2bb3becab53caaa3acc76e94f14f','[1.16282,1.00054,0.82162,0.722,0.60987,0.26739,0.32728,0.26288,0.52517,0.85235,0.38088]'::jsonb),
  ('d7262fc9-8870-4ade-ad9a-1c3f23d4cea7','demo4-11','v1-998abb940e5773c8fd7a07809be9faef26e5d59656b0d9cb24d311a967940999','[1.25049,1.00073,0.83468,0.74048,0.64966,0.25396,0.35821,0.26197,0.52377,0.88198,0.3704]'::jsonb),
  ('188c4892-cdf5-462e-b337-98ce6aade883','demo5-11','v1-5881dfbf7527e94e79eec05c5c3aa4b6bde06a2e314c4b99638284ba4c8d785a','[1.19917,0.99265,0.84137,0.73687,0.63857,0.2665,0.34822,0.29188,0.51413,0.86224,0.48887]'::jsonb),
  ('c97b7f32-f779-4584-912b-56748bc22e10','demo6-11','v1-759c56e34458745bd31719e9e19fb79595b93f2d4b0422e8360c424fa6715ac9','[1.20285,1.00986,0.82687,0.73092,0.66159,0.26407,0.36029,0.24847,0.5005,0.86073,0.4069]'::jsonb),
  ('poy-exemplo-ines','ines-13','v1-160daf0981071f11f95be80e7ed9ff80477170fdc8e9e120a539757c2a24fdda','[1.22424,1.00033,0.82592,0.72298,0.64509,0.24331,0.3556,0.27153,0.50838,0.86397,0.44047]'::jsonb)
), retratos AS (
  SELECT b.id, b.data AS original, e.chave, e.medidas,
    ARRAY['pages',(p.n-1)::text,'elements',(f.n-1)::text,'faceComparison'] AS caminho
  FROM public.poy_books b JOIN exemplos e ON b.id=e.livro
  CROSS JOIN LATERAL jsonb_array_elements(b.data->'pages') WITH ORDINALITY p(pagina,n)
  CROSS JOIN LATERAL jsonb_array_elements(p.pagina->'elements') WITH ORDINALITY f(foto,n)
  WHERE b.visibility='public' AND f.foto->>'id'=e.elemento AND f.foto->>'type'='photo'
    AND NOT (f.foto ? 'faceComparison') AND NOT (p.pagina ? 'sourceMemoryId')
    AND 'v1-' || encode(sha256(convert_to(f.foto->>'src','UTF8')), 'hex')=e.chave
)
UPDATE public.poy_books b SET
  data=jsonb_set(b.data,r.caminho,'true'::jsonb) ||
    jsonb_build_object('faceProfiles',coalesce(b.data->'faceProfiles','{}'::jsonb) ||
      jsonb_build_object(r.chave,r.medidas)),
  updated_at=clock_timestamp()
FROM retratos r WHERE b.id=r.id AND b.data=r.original
RETURNING b.data->>'name' AS livro, octet_length((b.data->'faceProfiles')::text) AS bytes_perfis;
