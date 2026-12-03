/* Entrada, biblioteca, leitura, área pessoal e propostas. */
function home() {
  if (main.querySelector('.brand-landing')) return;
  const books = [
    ['red', 'M97 1603 1293 1574 1270 1662 1285 1699 1275 1741 1281 1830 104 1825 64 1777 58 1651Z',
      'M135 1628 1284 1603 1270 1662 1285 1699 1275 1741 1273 1806 140 1794 119 1753 120 1677Z'],
    ['ink', 'M0 1358 1105 1316 1155 1365 1163 1518 1109 1578 0 1605Z',
      'M0 1389 1075 1346 1098 1396 1099 1494 1079 1546 0 1581Z'],
    ['wine', 'M10 1034 1383 1068 1382 1095 1367 1095 1360 1184 1379 1218 1366 1254 1373 1337 8 1349 0 1339 0 1047Z',
      'M51 1071 1367 1095 1359 1184 1378 1218 1366 1254 1368 1296 52 1313 26 1249 29 1132Z'],
    ['ink', 'M0 790 1096 800 1094 828 1085 828 1075 914 1088 946 1076 980 1082 1060 0 1034Z',
      'M0 819 1085 828 1075 914 1088 946 1076 980 1078 1025 0 1006Z'],
    ['white', 'M0 536 1224 513 1272 563 1269 739 1213 804 0 793Z',
      'M0 573 1180 550 1207 584 1199 710 1177 765 0 761Z'],
    ['red', 'M0 231 1153 258 1203 316 1197 456 1153 516 0 536Z',
      'M0 260 1114 292 1132 346 1134 435 1110 481 0 505Z']
  ];
  main.innerHTML = `<section class="brand-landing" aria-labelledby="landing-title">
    <svg class="brand-books" aria-hidden="true" viewBox="0 231 1384 1603" preserveAspectRatio="none">
      ${books.map(([color, cover, pages]) => `<g class="brand-book-edge">
        <path fill="var(--poy-${color})" d="${cover}"/>
        <path class="brand-book-pages" d="${pages}"/>
      </g>`).join('')}
    </svg>
    <h1 id="landing-title" aria-label="Pages of You">${brandWordmark()}</h1>
    <div class="brand-entry-stack">
      <svg class="brand-entry-top-book" aria-hidden="true" viewBox="0 0 1270 266" preserveAspectRatio="none">
        <path fill="var(--poy-white)" d="M8 20 1171 0 1218 50 1223 205 1168 262 7 266 8 243 18 242 15 182 0 146 16 114 23 49 12 50Z"/>
        <path class="brand-book-pages" d="M23 49 1139 30 1160 79 1159 178 1139 229 18 242 15 182 0 146 16 114Z"/>
      </svg>
      <a class="brand-entry" href="#area">
        <svg class="brand-entry-cover" aria-hidden="true" viewBox="0 0 1270 238" preserveAspectRatio="none">
          <path fill="var(--poy-red)" d="M78 9 1270 0 1246 87 1260 125 1249 170 1255 238 78 238 38 187 34 61Z"/>
          <path class="brand-book-pages" d="M112 39 1261 28 1246 87 1260 125 1249 170 1247 232 115 205 95 165 97 88Z"/>
        </svg>
        Aceder à área pessoal
        <svg class="brand-entry-arrow" aria-hidden="true" viewBox="0 0 100 100" preserveAspectRatio="none">
          <path d="M0 40 69 39 50 16 59 0 100 43 100 57 59 100 50 82 69 61 0 63Z"/>
        </svg>
      </a>
    </div>
  </section>`;
}

function library() {
  main.innerHTML =
    '<section class="page"><span class="eyebrow">Memórias que nos ligam</span><div class="section-head"><div><h1>A biblioteca</h1>' +
    '<p>Escolha um livro para conhecer as suas histórias.</p></div><label class="search"><span aria-hidden="true">⌕</span>' +
    '<input id="search" type="search" aria-label="Procurar uma pessoa" placeholder="Procurar uma pessoa…" value="' +
    e(query) + '"></label></div>' +
    '<div class="filters" aria-label="Categorias">' + ['Todos', 'Família', 'Amigos', 'Comunidade'].map(item =>
      '<button class="chip" data-filter="' + item + '" aria-pressed="' + (filter === item) + '">' + item +
      '</button>').join('') +
    '</div><div class="books" id="book-results"></div><p id="result-count" role="status" class="muted"></p></section>';
  updateResults();
  document.querySelector('#search').oninput = event => {
    query = event.target.value;
    updateResults();
  };
}

function reader(id) {
  const book = bookById(id);
  if (!accessible(book)) return missing();
  if (book.pages?.length || book.coverDesign || book.design ||
      book.memories.some(memory => memory.design) ||
      book.memories.every(memory => !memory.media)) {
    renderBookPreview(book, false);
    return;
  }
  page = Math.min(Math.max(page, 0), Math.max(book.memories.length - 1, 0));
  main.innerHTML = '<div class="page reader-page legacy-book-reader">' + back(owns(book) ? '#meus-livros' : '#inicio') +
    reading(book, book.memories[page]) + (book.memories.length > 1 ?
      '<div class="page-controls"><button class="button" data-action="previous" ' + (page === 0 ? 'disabled' : '') +
      '>Anterior</button><button class="button" data-action="next" ' + (page >= book.memories.length - 1 ? 'disabled' : '') +
      '>Seguinte</button></div>' : '') + (owns(book) ? '<div class="review-actions"><a class="button" href="#editar/' +
      e(id) + '">Editar</a></div><p class="code-label">Código do livro: ' + e(book.code) + '</p>' : '') + '</div>';
}

function area() {
  const options = [
    ['criar', 'Criar livro', 'M100 2h27v96h-27Z M172 2h27v96h-27Z M900 2h27v96h-27Z'],
    ['meus-livros', 'Meus livros', 'M850 2h28v96h-28Z'],
    ['codigo', 'Contribuir', 'M820 2h28v96h-28Z M900 2h28v96h-28Z'],
    ['recebidas', 'Memórias recebidas', 'M60 2h28v96h-28Z M130 2h28v96h-28Z']
  ];
  main.innerHTML = `<section class="stack-area" aria-labelledby="personal-area-title">
    <header class="stack-heading">
      <h1 id="personal-area-title">${cornerBrand()}</h1>
      <details class="stack-profile">
        <summary aria-label="Opções de perfil">
          <svg viewBox="0 0 24 24" width="28" height="28" aria-hidden="true">
            <circle cx="12" cy="7" r="5" fill="currentColor"/>
            <ellipse cx="12" cy="18" rx="7.5" ry="4" fill="currentColor"/>
          </svg>
        </summary>
        <div class="stack-profile-menu">
          <span>${e(user.name)}</span>
          <button type="button" class="text-button" data-action="logout">Terminar sessão</button>
        </div>
      </details>
    </header>
    <nav class="personal-book-stack" aria-label="Opções da área pessoal">
      ${options.map(([href, title, bands]) => `<a class="stack-book" href="#${href}" aria-label="${title}">
        <svg class="stack-spine" viewBox="0 0 1000 100" preserveAspectRatio="none" aria-hidden="true">
          <path fill="var(--cover)" d="M0 8 24 2H975L1000 8 982 94 962 98H30L14 94Z"/>
          <path fill="var(--bands)" d="${bands}"/>
        </svg>
        ${brandLettering(title)}
      </a>`).join('')}
    </nav>
  </section>`;
}

function myBooks() {
  main.dataset.section = 'my-books';
  const books = state.books.filter(owns).map(book => ({
    ...book,
    label: book.visibility === 'private' ? 'Privado' : 'Público',
    route: 'livro/', openLabel: 'Abrir livro', deleteAction: 'delete-book', deleteLabel: 'Eliminar livro'
  }));
  const drafts = (state.bookDrafts || []).filter(item => item.ownerId === user.id).map(({id, cache}) => ({
    ...cache.bookInfo, ...cache.values, id, coverDesign: cache.coverDesign,
    name: cache.values?.name || cache.bookInfo?.name || 'Livro sem título',
    label: 'Rascunho', route: 'rascunho/', openLabel: 'Continuar a editar',
    deleteAction: 'delete-book-draft', deleteLabel: 'Eliminar rascunho'
  }));
  const cover = book => designMarkup(book.coverDesign || defaultBookCover(book));
  const shelf = (items, id, heading, emptyText) =>
    '<div class="my-books-display">' +
    (items.length ? '<section class="owned-bookshelves shelf-book-list" aria-labelledby="' + heading + '">' +
      '<div class="shelf-book-detail" id="' + id + '" role="region" aria-labelledby="' + id + '-title" hidden></div>' +
      items.map((book, index) => '<div class="shelved-book"><div class="shelved-book-cover custom-book-thumbnail">' +
        '<div aria-hidden="true">' + cover(book) + '</div><button type="button" data-shelf-book="' + index +
        '" aria-controls="' + id + '" aria-expanded="false" aria-label="Ver detalhes de ' + e(book.name) +
        '"></button></div></div>').join('') +
      '</section>' : '<p>' + emptyText + '</p>') + '</div>';
  main.innerHTML = '<div class="page my-books-page identity-page">' + back() +
    '<nav class="identity-page-navigation" aria-label="Navegação da página">' + cornerBrand() + '</nav><div class="my-books-content">' +
    '<header class="my-books-heading"><h1 id="my-books-title" aria-label="Os meus livros">' + brandLettering('Os meus livros') + '</h1></header>' +
    shelf(books, 'owned-book-detail', 'my-books-title', 'Ainda não tens livros.') +
    '<section class="saved-drafts"><h2 id="saved-drafts-title">Rascunhos guardados</h2>' +
    shelf(drafts, 'draft-book-detail', 'saved-drafts-title', 'Ainda não tens rascunhos guardados.') +
    '</section></div></div>';

  bindBookShelf('owned-book-detail', books, cover);
  bindBookShelf('draft-book-detail', drafts, cover);
}

function bindBookShelf(id, items, cover) {
  const detail = document.getElementById(id);
  if (!detail) return;
  const shelf = detail.parentElement;
  let selectedCover;
  const restoreCover = () => {
    if (!selectedCover) return;
    selectedCover.closest('.shelved-book').hidden = false;
    selectedCover.setAttribute('aria-expanded', 'false');
  };
  const closeDetail = () => {
    detail.hidden = true;
    restoreCover();
    shelf?.getAnimations({subtree: true}).forEach(animation => {
      if (animation.id === 'shelf-cover-move') animation.cancel();
    });
    selectedCover?.focus();
    selectedCover = null;
  };
  shelf?.addEventListener('click', event => {
    const button = event.target.closest('[data-shelf-book]');
    if (!button) return;
    const book = items[Number(button.dataset.shelfBook)];
    const bookId = e(book.id);
    const animate = window.matchMedia('(prefers-reduced-motion: no-preference)').matches;
    const coverBounds = new Map();
    if (animate) {
      shelf.querySelectorAll('.shelved-book:not([hidden]) .shelved-book-cover').forEach(node => {
        coverBounds.set(node, node.getBoundingClientRect());
      });
    }
    restoreCover();
    selectedCover = button;
    button.setAttribute('aria-expanded', 'true');
    const slot = button.closest('.shelved-book');
    slot.before(detail);
    slot.hidden = true;
    detail.innerHTML = '<div class="featured-book"><div class="featured-book-cover custom-book-thumbnail" aria-hidden="true">' +
      cover(book) + '</div><div class="shelved-book-info">' +
      '<h2 id="' + id + '-title" tabindex="-1">' + e(book.name) + '</h2>' +
      '<span class="badge">' + book.label + '</span>' +
      '<a class="button" href="#' + book.route + bookId + '">' + book.openLabel + '</a>' +
      '<button type="button" class="text-button danger" data-action="' + book.deleteAction +
      '" data-id="' + bookId + '">' + book.deleteLabel + '</button></div></div>';
    detail.hidden = false;
    if (animate) {
      const featuredCover = detail.querySelector('.featured-book-cover');
      animateShelfCover(featuredCover, coverBounds.get(button.parentElement));
      for (const [node, bounds] of coverBounds) {
        if (node !== button.parentElement) animateShelfCover(node, bounds);
      }
    }
    detail.querySelector('h2').focus();
  });
  detail.addEventListener('keydown', event => {
    if (event.key === 'Escape') closeDetail();
  });
}

function animateShelfCover(cover, from) {
  cover.getAnimations().forEach(animation => {
    if (animation.id === 'shelf-cover-move') animation.cancel();
  });
  const to = cover.getBoundingClientRect();
  if (!from?.width || !to.width) return;
  const animation = cover.animate([
    {translate: (from.left - to.left) + 'px ' + (from.top - to.top) + 'px', scale: from.width / to.width},
    {translate: '0px 0px', scale: 1}
  ], {duration: 480, easing: 'cubic-bezier(.2, .75, .25, 1)'});
  animation.id = 'shelf-cover-move';
}

function deleteSavedBook(id, isDraft) {
  const allowed = () => isDraft ? (state.bookDrafts || []).some(item => item.id === id && item.ownerId === user?.id) : owns(bookById(id));
  if (!user || !allowed()) return;
  confirmDialog(isDraft ? 'Eliminar este rascunho?' : 'Eliminar este livro?',
    isDraft ? 'O rascunho será eliminado. O livro publicado mantém-se.' :
    'O livro e os pedidos associados serão eliminados online e deixarão de estar disponíveis nos dois sites. Esta ação não pode ser desfeita.', async () => {
      if (!user || !allowed()) return;
      if (!await (isDraft ? localTransaction : transaction)(() => {
        if (isDraft) state.bookDrafts = (state.bookDrafts || []).filter(item => item.id !== id || item.ownerId !== user.id);
        else {
          state.books = state.books.filter(book => book.id !== id);
          state.pending = state.pending.filter(item => item.bookId !== id);
          state.bookDrafts = (state.bookDrafts || []).filter(item => item.bookId !== id);
        }
      })) return;
      if (isDraft ? editorCache?.savedDraftId === id : editorCache?.key === 'book/' + id) {
        editorCache = null;
        draft = null;
        dirty = false;
      }
      myBooks();
      announce(isDraft ? 'Rascunho eliminado.' : 'Livro eliminado.');
    }, 'Eliminar', 'Cancelar');
}

async function saveBookDraft() {
  if (draftSaving || !user || !editorCache?.key.startsWith('book/')) return false;
  draftSaving = true;
  const generation = sessionGeneration;
  const wasInert = main.inert;
  main.inert = true;
  try {
  const form = document.querySelector('#book-form');
  if (form) editorCache.values = Object.fromEntries(new FormData(form));
  const id = editorCache.savedDraftId || uid();
  const cache = structuredClone({
    ...editorCache,
    savedDraftId: id
  });
  delete cache.designHistories;
  const bookId = cache.key.split('/')[1];
  if (bookId !== 'new' && !owns(bookById(bookId))) return false;
  if (!await localTransaction(() => {
      state.bookDrafts ||= [];
      const item = {
        id,
        ownerId: user.id,
        bookId: bookId === 'new' ? null : bookId,
        cache,
        updatedAt: new Date().toISOString()
      };
      const index = state.bookDrafts.findIndex(entry => entry.id === id && entry.ownerId === user.id);
      if (index < 0) state.bookDrafts.push(item);
      else state.bookDrafts[index] = item;
    })) return false;
  if (generation !== sessionGeneration) return false;
  editorCache.savedDraftId = id;
  dirty = false;
  const status = document.querySelector('#draft-state');
  if (status) status.textContent = 'Rascunho guardado';
  announce('Rascunho guardado neste navegador. Pode continuar em Meus livros.');
  return true;
  } finally {
    draftSaving = false;
    main.inert = wasInert;
  }
}

function resumeBookDraft(id) {
  const item = (state.bookDrafts || []).find(entry => entry.id === id && entry.ownerId === user.id);
  if (!item) return missing();
  if (item.bookId && !owns(bookById(item.bookId))) return missing();
  editorCache = structuredClone(item.cache);
  draft = null;
  history.replaceState(null, '', item.bookId ? '#editar/' + item.bookId : '#criar');
  editor('book', item.bookId || undefined);
  dirty = false;
  document.querySelector('#draft-state').textContent = 'Rascunho guardado';
}

function proposals() {
  main.dataset.section = 'received';
  const items = received();
  main.innerHTML = '<div class="page identity-page received-page">' + back() +
    '<nav class="identity-page-navigation" aria-label="Navegação da página">' + cornerBrand() + '</nav>' +
    '<h1 class="screen-brand" aria-label="Memórias recebidas">' + brandLettering('Memórias recebidas') + '</h1><div class="received-books">' + (items.length ? items.map(
        item => '<article><a class="received-book" href="#pedido/' + e(item.id) +
        '"><div><h2>Memória de ' + e(item.author) +
        '</h2><p>Para o livro de ' + e(bookById(item.bookId)?.name) +
        '</p></div><span class="received-book-action">Ver memória <i class="paper-arrow" aria-hidden="true"></i></span></a></article>').join('') :
      '<p>Não há memórias pendentes.</p>') + '</div></div>';
}

function proposalDetail(id, outgoing = false) {
  const item = (outgoing ? sent() : received()).find(entry => entry.id === id);
  const book = item && bookById(item.bookId);
  if (!item || !book) return missing();
  main.innerHTML = '<div class="page reader-page">' + back(outgoing ? '#enviadas' : '#recebidas', outgoing ?
      'Voltar às propostas enviadas' : 'Voltar às memórias recebidas') +
    '<div class="page-top"><h1>' + e(item.title) + '</h1><span class="badge">' + statusText(item.status) +
    '</span></div>' + reading(book, item, true) +
    (outgoing ? '<p class="notice">' + ({
        accepted: 'A memória já faz parte do livro.',
        rejected: 'O responsável recusou a proposta. O livro não foi alterado.',
        cancelled: 'Cancelou este pedido. O livro não foi alterado.'
      } [item.status] || 'Aguarda revisão. A memória ainda não está publicada.') +
      '</p><div class="panel-actions">' +
      (item.status === 'pending' ? '<button class="button secondary" data-action="withdraw" data-id="' + e(
        id) + '">Cancelar pedido</button>' : '') +
      (accessible(book) ? '<a class="button" href="#livro/' + e(book.id) + '">Ver livro</a>' : '') +
      '</div>' :
      '<div class="review-actions"><button class="button secondary" data-action="reject" data-id="' + e(id) +
      '">Recusar pedido</button>' +
      '<button class="button" data-action="accept" data-id="' + e(id) + '">Aceitar pedido</button></div>') +
    '</div>';
}

function codeForm() {
  main.dataset.section = 'contribute';
  main.innerHTML = '<div class="page auth-page identity-page identity-cover book-form-page contribute-cover">' + back() +
    '<section class="auth-card"><h1 aria-label="Contribuir">' + brandLettering('Contribuir') + '</h1>' +
    '<p>Introduza o código partilhado pelo responsável.</p><form id="code-form"><div class="field"><label for="code">Código do livro *</label>' +
    '<input id="code" name="code" required maxlength="60" placeholder="Ex.: POY-AMELIA" aria-describedby="code-error"></div>' +
    '<p id="code-error" class="form-error" role="alert"></p><button class="button">Abrir e adicionar memória <i class="paper-arrow" aria-hidden="true"></i></button></form>' +
    '</section></div>';
  document.querySelector('#code-form').onsubmit = event => {
    event.preventDefault();
    const code = new FormData(event.target).get('code').trim().toUpperCase();
    const book = state.books.find(item => item.code?.toUpperCase() === code);
    if (!accessible(book)) {
      document.querySelector('#code-error').textContent =
        'Código inválido ou livro indisponível. Confirme e tente novamente.';
      return;
    }
    navigate('#contribuir/' + book.id);
  };
}

/* 09. Editor em três colunas: navegação, livro e propriedades.
   Mantém o formulário original e a validação nativa, sem duplicar dados. */
