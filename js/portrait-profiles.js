// Recalcula apenas fotografias novas ou alteradas. Reconstruir o índice
// remove automaticamente retratos eliminados, desautorizados ou privados.
async function preparePortraitProfiles(book, previous = {}) {
  const profiles = {};
  let reader;
  try {
    for (const src of authorizedPortraits(book)) {
      const key = await portraitKey(src);
      if (validProportions(previous?.[key])) {
        profiles[key] = previous[key];
        continue;
      }
      if (!reader) {
        try { reader = await createFaceReader(); }
        catch { throw new Error('Não foi possível carregar o modelo facial. Verifica a ligação ou desativa a comparação no retrato antes de publicar.'); }
      }
      const photo = new Image();
      photo.src = src;
      await photo.decode();
      const shape = reader.measure(photo, photo.naturalWidth, photo.naturalHeight);
      if (!validProportions(shape)) {
        throw new Error('Usa uma fotografia frontal com um único rosto nítido ou desativa a comparação nessa fotografia.');
      }
      profiles[key] = shape.map(value => Number(value.toFixed(5)));
    }
    return profiles;
  } finally {
    reader?.close();
  }
}
