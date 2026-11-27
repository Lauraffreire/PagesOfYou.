/* Componentes de apresentação, formulários e mensagens acessíveis. */
async function save() {
  try {
    if (user) await PoyDraftStore.write(user.id, state.bookDrafts || []);
    return true;
  } catch {
    announce('Não foi possível guardar. O armazenamento do navegador pode estar cheio ou desativado.');
    return false;
  }
}

function announce(message) {
  document.querySelector('#status').textContent = message;
  clearTimeout(announce.timer);
  announce.timer = setTimeout(() => document.querySelector('#status').textContent = '', 6000);
}

function route() {
  const [view, id] = location.hash.slice(1).split('/');
  return {
    view: view || 'inicio',
    id
  };
}

function bookById(id) {
  return state.books.find(book => book.id === id);
}

function cover(book) {
  if (book.coverDesign) return '<div class="cover custom-cover">' + designMarkup(book.coverDesign) + '</div>';
  return `<div class="cover" style="--cover:${/^#[a-f0-9]{6}$/i.test(book.color) ? book.color : '#697658'}"><small>PAGES OF YOU</small><span class="cover-name">${e(book.name)}</span><span class="cover-symbol" aria-hidden="true">${e(book.symbol || '✳')}</span></div>`;
}

function card(book, personal = false) {
  return `<article>
    <a class="book-card" href="#livro/${e(book.id)}" aria-label="Ler o livro de ${e(book.name)}">
    <div class="book-stage">${cover(book)}</div>
    <div class="book-meta">
    <div>
    <h3>${e(book.name)}</h3>
    <p>${book.memories.length} memórias</p>
    </div>
    <span class="book-arrow paper-arrow paper-arrow-diagonal" aria-hidden="true"></span>
    </div>
    </a>${personal ? `<div class="panel-actions">
    <a class="text-button" href="#editar/${e(book.id)}">Editar livro</a>
    <span class="badge">${book.visibility === 'private' ? 'Privado' : 'Público'}</span>
    </div>` : ''}</article>`;
}

function updateResults() {
  const normalized = value => value.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase();
  const books = state.books.filter(book => book.visibility === 'public' && (filter === 'Todos' || book
    .category === filter) && normalized(book.name).includes(normalized(query)));
  document.querySelector('#book-results').innerHTML = books.length ? books.map(book => card(book)).join('') :
    '<div class="empty"><h3>Não encontrámos esse livro.</h3><p>Experimente outro nome ou selecione «Todos».</p><button class="button secondary" data-action="clear-search">Limpar pesquisa e filtros</button></div>';
  document.querySelector('#result-count').textContent =
    `${books.length} livros públicos para descobrir`;
}

function media(memory) {
  if (!memory.media || !
    /^data:(image\/(png|jpeg|webp|gif)|audio\/(mpeg|wav|ogg|mp4)|video\/(mp4|webm));base64,/.test(memory
      .media)) return '';
  const src = e(memory.media);
  if (memory.media.startsWith('data:image/'))
  return `<img class="media" src="${src}" alt="${e(memory.mediaDescription || memory.title)}">`;
  return memory.media.startsWith('data:audio/') ?
    `<audio class="media" controls src="${src}" aria-label="${e(memory.title)}"></audio>` :
    `<video class="media" controls src="${src}" aria-label="${e(memory.title)}"></video>`;
}

function reading(book, memory, preview = false) {
  if (memory?.design) return '<div class="memory-composition">' + designMarkup(memory.design) +
    '<p class="memory-credit">Partilhada por ' + e(memory.author) + '</p></div>';
  if (book.design && !memory) return designMarkup(book.design);
  return `<div class="reading ${book.layout === 'minimal' ? 'minimal' : ''}"><section class="dedication"><span class="eyebrow">${preview ? 'Pré-visualização' : 'Um livro de memórias'}</span><h2>${e(book.name)}</h2><p><em>${e(book.subtitle)}</em></p><span aria-hidden="true">✳</span></section><section>${memory ? `<span class="eyebrow">Uma memória partilhada</span><h2>${e(memory.title)}</h2>${media(memory)}<p>${e(memory.text)}</p><small class="muted">Partilhada por ${e(memory.author)}</small>` : '<h2>Uma história por começar</h2><p>As primeiras memórias vão dar vida a estas páginas.</p>'}</section></div>`;
}

function editorForm(kind, book) {
  const form = document.createElement('form');
  const isBook = kind === 'book';
  form.id = isBook ? 'book-form' : 'memory-form';
  form.innerHTML = isBook ?
    '<input type="hidden" name="name" value="' + e(book?.name || '') + '">' +
    '<div class="field"><label for="online-visibility">Quem pode consultar?</label>' +
    '<select id="online-visibility" name="visibility"><option value="public">Público — biblioteca e instalação</option>' +
    '<option value="private">Privado — apenas a minha conta</option></select></div>' :
    '<div class="field"><label for="author">O seu nome e relação com a pessoa *</label>' +
    '<input id="author" name="author" required maxlength="90" autocomplete="name"></div>';
  form.insertAdjacentHTML('beforeend',
    '<div class="panel-actions"><button class="button" type="submit">Pré-visualizar <i class="paper-arrow" aria-hidden="true"></i></button>' +
    '<button class="text-button" type="button" data-action="cancel">Cancelar</button></div>');
  return form;
}

function about() {
  main.innerHTML = `<article class="page prose">
    <span class="eyebrow">Sobre o projeto</span>
    <h1>Uma vida nunca cabe numa só história.</h1>
    <p>O Pages of You reúne histórias e memórias sobre pessoas e momentos partilhados. Cada livro pode incluir histórias, fotografias e vozes de quem faz parte da sua vida.</p>
    <h2>Memórias construídas em conjunto</h2>
    <p>Qualquer visitante pode explorar a biblioteca pública e propor uma memória. A pessoa responsável pelo livro revê cada contributo, podendo aceitá-lo ou recusá-lo. Cada relato é identificado como uma perspetiva pessoal.</p>
    <h2>Um lugar para voltar, ao seu ritmo</h2>
    <p>Recordar pode trazer emoções diferentes. Pode parar a leitura a qualquer momento e regressar quando desejar. Não há reprodução automática de áudio ou vídeo.</p>
    <h2>Esta primeira versão</h2>
    <p>Este é um projeto académico em HTML, CSS e JavaScript, ligado ao Supabase. Os livros publicados são guardados online. Os livros públicos aparecem também na instalação; os privados ficam acessíveis apenas na conta responsável. Os rascunhos ficam guardados neste navegador.</p>
    <a class="button" href="#biblioteca">Explorar a biblioteca <i class="paper-arrow" aria-hidden="true"></i></a>
    </article>`;
}

function missing() {
  main.innerHTML =
    '<div class="page"><h1>Não encontrámos este livro.</h1><p>Pode ter sido removido ou a ligação estar incompleta.</p><a class="button" href="#biblioteca">Voltar à biblioteca</a></div>';
}

function openModal(html) {
  document.querySelector('#modal-content').innerHTML = html;
  if (!modal.open) modal.showModal();
}
// Contornos das letras recortadas da identidade visual.
const brandGlyphs = {
  A: [106, 'M0 99 39 1 63 0 106 96 76 100 64 75 36 75 27 99Z M40 61 58 60 48 35Z'],
  B: [64, 'M0 1Q47-4 55 14Q62 30 37 43Q69 52 62 74Q53 99 3 100Z'],
  C: [70, 'M67 0 70 18Q32 18 29 49Q27 80 69 76L69 98Q40 105 19 91Q-4 77 0 47Q6 5 67 0Z'],
  D: [72, 'M0 1Q32-4 53 12Q76 29 71 59Q64 95 1 100Z'],
  E: [69, 'M0 2 65 0 67 17 30 19 30 39 65 37 66 55 30 57 31 82 68 80 69 101 2 100Z'],
  F: [66, 'M0 2 64 0 66 18 30 19 29 39 63 37 63 56 28 57 29 100 1 101Z'],
  G: [94, 'M77 1 81 16Q54 15 42 32Q27 54 40 69Q49 81 67 80L67 63 55 62 55 48 94 45 92 91Q79 103 52 103Q19 104 5 80Q-9 55 9 29Q32-3 77 1Z'],
  I: [29, 'M0 2 27 1 29 99 0 100Z'],
  L: [73, 'M1 1 29 0 28 77 73 72 72 99 0 98Z'],
  M: [115, 'M0 99 15 3 32 1 57 43 83 2 99 1 115 97 87 100 77 50 57 86 33 50 25 99Z'],
  N: [88, 'M0 0 20 7 60 58 59 1 87 1 88 100 59 98 25 58 23 99 0 100Z'],
  O: [96, 'M49 0C78-2 98 21 96 52C94 81 73 102 47 102C18 101-2 80 0 48C1 23 27 0 49 0Z M55 16C43 23 33 39 34 54C34 72 41 82 48 84C57 78 61 63 60 46C60 33 59 20 55 16Z'],
  P: [69, 'M0 1Q34-3 56 9Q72 17 69 33Q65 54 27 63L29 98 1 100Z'],
  R: [75, 'M0 1Q63-4 69 17Q77 36 44 54L75 86 59 101 29 67 29 99 0 101Z'],
  S: [65, 'M60 0 64 18Q21 19 45 43Q70 62 64 79Q57 104 7 101L1 77Q40 78 22 61Q-8 42 1 23Q13 0 60 0Z'],
  T: [80, 'M0 1 80 0 80 20 55 20 50 99 26 100 24 20 0 21Z'],
  U: [84, 'M0 1 30 2Q28 63 33 75Q42 94 49 73Q55 58 54 1L84 2Q85 46 80 70Q74 100 45 102Q10 104 3 72Q-1 52 0 1Z'],
  V: [108, 'M0 3 36 0 57 63 79 1 108 2 70 99 34 101Z'],
  Y: [93, 'M0 10 24 0 47 33 67 0 93 6 57 60 56 102 21 102 33 55Z'],
  '.': [34, 'M0 75 33 73 34 106 2 108Z']
};

function brandLettering(text) {
  let width = 0;
  const paths = [...text.toUpperCase()].map(character => {
    if (character === ' ') {
      width += 35;
      return '';
    }
    const [letter, mark] = character.normalize('NFD');
    const [advance, path] = brandGlyphs[letter];
    const accent = {
      '\u0301': ' M36-10 56-29 73-26 55-10Z',
      '\u0303': ' M22-9Q26-31 43-26L56-21Q64-17 68-27L81-24Q76-4 60-8L44-13Q36-17 33-8Z'
    }[mark] || '';
    const glyph = '<path transform="translate(' + width + ')" d="' + path + accent + '"/>';
    width += advance + 8;
    return glyph;
  }).join('');
  return '<svg class="brand-lettering" aria-hidden="true" viewBox="0 -30 ' + (width - 8) +
    ' 140"><g fill="currentColor" fill-rule="evenodd">' + paths + '</g></svg>';
}

function brandWordmark() {
  return '<span class="brand-wordmark" aria-hidden="true">' + brandLettering('Pages') +
    '<span class="brand-wordmark-line">' + brandLettering('Of') +
    '<span class="brand-you">' + brandLettering('You') + '</span>' + brandLettering('.') + '</span></span>';
}

function cornerBrand() {
  return '<a class="corner-brand" href="#inicio" aria-label="Pages of You, início">' + brandWordmark() + '</a>';
}
