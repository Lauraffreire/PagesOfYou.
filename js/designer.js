/* Editor visual local. As coordenadas usam uma página de 600 × 840. */
let designSelectionIds = new Set();
let designSelection = null,
  designUndo = [],
  designRedo = [];
const designColor = value => /^#[0-9a-f]{6}$/i.test(value) ? value : '#d9d9d9';
const bookPalette = [
  ['#ef3b2d', 'Vermelho vivo'], ['#570900', 'Vinho'],
  ['#241816', 'Carvão'], ['#fffdfd', 'Branco']
];
const coverDetails = [
  {label: 'Faixa lateral', shapes: [[32, 0, 18, 840]]},
  {label: 'Linhas no topo', shapes: [[75, 34, 450, 7], [75, 50, 450, 3]]},
  {label: 'Etiqueta', shapes: [[125, 565, 350, 120]]},
  {label: 'Selo redondo', shapes: [[440, 665, 92, 92, 'ellipse']]}
];
const designNumber = (value, min, max) => Math.max(min, Math.min(max, Number(value) || 0));
const pagePatterns = [
  ['none', 'Sem padrão'],
  ['lines', 'Linhas'],
  ['grid', 'Grelha'],
  ['dots', 'Pontos'],
  ['stripes', 'Riscas']
];
const pagePattern = value => pagePatterns.some(([key]) => key === value) ? value : 'none';

function baseDesignMarkup(design, editable = false) {
  return '<div class="design-sheet page-pattern-' + pagePattern(design.pattern) +
    '" style="background-color:' + designColor(design.background) + '" ' + (editable ? 'id="design-sheet"' :
      '') + '>' + design.elements.map(item => {
      const selected = editable && item.id === designSelection;
      return '<div class="design-element ' + (selected ? 'selected' : '') + '" ' + (editable ?
          'tabindex="0" role="button" aria-label="' + e(['text', 'photo', 'audio'].includes(item.type) ?
            item.text : PoyObjects.findShape(item.shape)?.label || (item.type === 'ellipse' ? 'Elipse' : 'Retângulo')) + '" data-design-id="' + e(item
            .id) + '"' : '') + ' style="left:' + item.x / 6 + '%;top:' + item.y / 8.4 + '%;width:' + item
        .width / 6 + '%;height:' + item.height / 8.4 + '%;transform:rotate(' + item.rotation +
        'deg);background:' + (item.type === 'text' ? 'transparent' : designColor(item.color)) + ';color:' +
        designColor(item.type === 'postit' ? (item.textColor || '#4e4634') : item.color) +
        ';border-radius:' + (item.type === 'ellipse' ? '50%' : '0') +
        ';font-size:' + item.fontSize / 6 + 'cqw;font-family:var(--sans);text-align:' + (['left', 'center', 'right'].includes(item.align) ?
          item.align : 'left') + ';font-weight:' + (item.bold ? '700' : '400') + '">' + (item.type ===
          'text' ? e(item.text) : '') + '</div>';
    }).join('') + '</div>';
}

function editBookSpine() {
  const presets = PoyObjects.siteSpinePresets.filter(preset => preset.id !== 'site-outline');
  const [firstPreset] = presets;
  const spinePalette = [
    ['#f4e6cc', 'Creme'], ['#f43220', 'Vermelho vivo'], ['#680e0e', 'Vinho'],
    ['#2b201d', 'Carvão'], ['#fffdfd', 'Branco']
  ];
  const value = {
    title: editorCache.values?.name || editorCache.bookInfo?.name || 'O meu livro',
    fontSize: 28,
    direction: 'down',
    background: firstPreset.background,
    color: PoyObjects.spineTextColor(firstPreset),
    format: firstPreset.id,
    pattern: 'none',
    patternColor: firstPreset.patternColor,
    ...editorCache.spine
  };
  let format = PoyObjects.spineFormat(value.format);
  let pattern = pagePattern(value.pattern);
  const fontSize = size => size !== '' && Number.isFinite(Number(size)) && Number(size) >= 0 ? Number(size) : 28;
  const details = [...presets, { id: 'plain', label: 'Lisa', background: '#680e0e' }];
  const colorField = (name, label) => {
    const current = designColor(value[name]).toLowerCase();
    const saved = spinePalette.some(([color]) => color === current) ? '' :
      '<input type="radio" name="' + name + '" value="' + current + '" checked hidden>';
    return '<div class="spine-color-group" role="group" aria-label="' + label + '"><span>' + label + '</span>' +
      '<div class="spine-swatches">' + saved + spinePalette.map(([color, title]) =>
        '<input type="radio" class="spine-swatch" name="' + name + '" value="' + color +
        '" aria-label="' + title + '" title="' + title + '" style="--swatch:' + color + '"' +
        (color === current ? ' checked' : '') + '>').join('') + '</div></div>';
  };
  openModal('<div class="spine-dialog-heading"><h2 id="modal-title">Editar lombada</h2>' +
    '<button type="button" class="spine-close" data-action="close-modal" aria-label="Fechar edição da lombada">' +
    '<svg class="close-cross" viewBox="0 0 24 24" aria-hidden="true"><path fill="currentColor" d="M3 1 12 9 20 1 23 4 15 12 23 20 20 23 12 15 4 23 1 20 9 12 1 4Z"/></svg></button></div>' +
    '<form id="spine-form">' +
    '<div class="spine-editor"><div class="spine-settings">' +
    '<fieldset><legend>Cores</legend><div class="spine-colors">' +
    colorField('background', 'Fundo') + colorField('patternColor', 'Detalhes') + colorField('color', 'Letras') +
    '</div><label class="field spine-corners">Bordas<select name="corners">' +
    '<option value="straight">Recortadas</option><option value="rounded">Arredondadas</option>' +
    '</select></label></fieldset><fieldset><legend>Texto</legend>' +
    '<label class="field">Texto da lombada (opcional)<input name="title" maxlength="100" value="' + e(value.title) + '"></label>' +
    '<div class="spine-text-properties">' +
    '<label class="field">Tamanho das letras<input name="fontSize" type="number" step="any" value="' + fontSize(value.fontSize) + '"></label>' +
    '<label class="field">Sentido do texto<select name="direction"><option value="down">De cima para baixo</option>' +
    '<option value="up">De baixo para cima</option></select></label></div></fieldset>' +
    '<fieldset class="spine-detail-settings"><legend>Detalhes</legend><div class="spine-format-options">' +
    details.map(detail =>
      '<button type="button" data-spine-format="' + detail.id + '"><i class="spine-format-sample" aria-hidden="true" style="' +
      'background-color:' + detail.background + ';' + PoyObjects.spineArt(detail.id, detail.patternColor) +
      'clip-path:' + PoyObjects.spineContour(detail.id) +
      '"></i><small>' + detail.label + '</small></button>'
    ).join('') + '</div></fieldset></div>' +
    '<figure class="spine-preview-panel"><figcaption>Pré-visualização</figcaption>' +
    '<div class="spine-preview"><i class="spine-art" aria-hidden="true"></i><span></span></div></figure></div>' +
    '<div class="spine-actions"><button class="button" type="submit">Guardar lombada</button>' +
    '<button class="button secondary" type="button" id="cancel-spine">Cancelar</button></div></form>');
  const form = document.querySelector('#spine-form');
  form.elements.direction.value = value.direction === 'up' ? 'up' : 'down';
  form.elements.corners.value = value.corners ||
    (PoyObjects.spinePreset(format)?.radius ? 'rounded' : 'straight');
  const read = () => ({
    title: form.elements.title.value.trim(),
    format,
    corners: form.elements.corners.value === 'rounded' ? 'rounded' : 'straight',
    background: designColor(form.elements.background.value),
    color: designColor(form.elements.color.value),
    pattern,
    patternColor: designColor(form.elements.patternColor.value),
    fontSize: fontSize(form.elements.fontSize.value),
    direction: form.elements.direction.value === 'up' ? 'up' : 'down'
  });
  const preview = () => {
    const spine = read();
    const node = form.querySelector('.spine-preview');
    node.className = 'spine-preview spine-pattern-' + spine.pattern;
    node.style.backgroundColor = spine.background;
    node.style.clipPath = PoyObjects.spineContour(spine.format);
    node.classList.toggle('spine-rounded', spine.corners === 'rounded');
    node.querySelector('.spine-art').style.cssText = PoyObjects.spineArt(spine.format, spine.patternColor);
    form.querySelectorAll('[data-spine-format]').forEach(button => {
      button.setAttribute('aria-pressed', String(button.dataset.spineFormat === spine.format));
    });
    node.style.setProperty('--spine-pattern-color', spine.patternColor);
    node.style.color = spine.color;
    node.querySelector('span').textContent = spine.title;
    node.querySelector('span').style.fontSize = spine.fontSize + 'px';
    node.querySelector('span').style.transform = spine.direction === 'up' ? 'rotate(180deg)' : '';
  };
  form.oninput = preview;
  form.querySelectorAll('[data-spine-format]').forEach(button => button.onclick = () => {
    format = button.dataset.spineFormat;
    pattern = 'none';
    preview();
  });
  form.onsubmit = event => {
    event.preventDefault();
    if (!form.reportValidity()) return;
    editorCache.spine = read();
    designChanged();
    closeModal();
  };
  form.querySelector('#cancel-spine').onclick = closeModal;
  preview();
}

function activeDesign() {
  return editorCache.designMode === 'cover' ? editorCache.coverDesign : editorCache.pages?.[editorCache
    .pageIndex || 0
  ] || editorCache.design;
}

function replaceActiveDesign(value) {
  if (editorCache.designMode === 'cover') editorCache.coverDesign = value;
  else if (editorCache.pages) {
    editorCache.pages[editorCache.pageIndex || 0] = value;
    editorCache.design = editorCache.pages[0];
  } else editorCache.design = value;
}

function designSnapshot() {
  designUndo.push(JSON.stringify(activeDesign()));
  if (designUndo.length > 60) designUndo.shift();
  designRedo = [];
}

function designChanged() {
  dirty = true;
  const status = document.querySelector('#draft-state');
  if (status) status.textContent = 'Alterações por guardar';
}

function defaultBookCover(book = {}) {
  return {
    background: /^#[a-f0-9]{6}$/i.test(book.color) ? book.color : '#697658',
    elements: [{
      id: 'cover-title', type: 'text', text: book.name || 'O meu livro',
      x: 55, y: 65, width: 490, height: 180, rotation: 0,
      color: '#ffffff', fontSize: 48, font: 'sans', align: 'left', bold: false
    }]
  };
}

// As memórias recebidas são integradas como páginas com autoria e origem preservadas.
function bookContentPages(book) {
  const pages = structuredClone(book.pages?.length ? book.pages : book.design ? [book.design] : []);
  (book.memories || []).forEach((memory, index) => {
    const key = memory.id || 'legacy-memory-' + index;
    const existingIndex = pages.findIndex(page => page.sourceMemoryId === key);
    const design = structuredClone(memory.design || {
      background: '#fffdf6',
      elements: [{ id: 'memory-text-' + index, type: 'text', x: 55, y: 65, width: 490,
        height: 650, rotation: 0, color: '#333333', fontSize: 25, font: 'sans', align: 'left',
        text: [memory.title, memory.text, memory.author].filter(Boolean).join('\n\n') }]
    });
    design.sourceMemoryId = key;
    if (memory.design && memory.author) design.elements.push({
      id: 'memory-credit-' + index, type: 'text', text: 'Partilhada por ' + memory.author,
      x: 55, y: 770, width: 490, height: 50, rotation: 0, color: '#5f6c65', fontSize: 18,
      font: 'sans', align: 'right'
    });
    if (!memory.design && /^data:image\/(png|jpeg|webp|gif);base64,/.test(memory.media || '')) {
      design.elements[0].height = 280;
      design.elements.push({ id: 'memory-photo-' + index, type: 'photo', src: memory.media,
        text: memory.mediaDescription || memory.title || 'Fotografia', x: 55, y: 380,
        width: 490, height: 340, rotation: 0, zoom: 100, cropX: 50, cropY: 50 });
    }
    if (existingIndex >= 0) pages[existingIndex] = design; else pages.push(design);
  });
  return pages;
}

function setupBaseDesigner(book) {
  editorCache.design ||= structuredClone(book?.design || {
    background: '#ffffff',
    elements: []
  });
  const isBook = editorCache.key.startsWith('book/');
  if (isBook) editorCache.spine ||= structuredClone(book?.spine || {});
  if (isBook) editorCache.coverDesign ||= structuredClone(book?.coverDesign || defaultBookCover(
    book || { ...editorCache.bookInfo, ...editorCache.values }));
  if (isBook) {
    if (!editorCache.pages) {
      const memories = editorCache.memories || [];
      memories.forEach(memory => { memory.id ||= uid(); });
      const existingPages = book?.pages?.map(page => {
        const match = /^legacy-memory-(\d+)$/.exec(page.sourceMemoryId || '');
        return match && memories[Number(match[1])] ? { ...page, sourceMemoryId: memories[Number(match[1])].id } : page;
      });
      const pages = book ? bookContentPages({ ...book, pages: existingPages, memories }) : [];
      editorCache.pages = pages.length ? pages : [editorCache.design, { background: '#ffffff', elements: [] }];
    }
    editorCache.design = editorCache.pages[0];
    editorCache.pageIndex ||= 0;
  }
  editorCache.designMode ||= 'design';
  editorCache.designHistories = {};
  designSelection = null;
  designUndo = [];
  designRedo = [];
  const shell = document.querySelector('.editor-page');
  shell.classList.add('visual-editor');
  const sidebar = shell.querySelector('.editor-sidebar');
  sidebar.insertAdjacentHTML('beforeend',
    '<div class="design-tools"><h2>Adicionar</h2>' +
    '<button type="button" data-design-add="text" aria-label="Texto" title="Texto"><span class="shape-menu-preview" aria-hidden="true">T</span></button>' +
    PoyObjects.shapes.map(shape => {
      const basic = ['rectangle', 'ellipse'].includes(shape.id);
      return '<button type="button" data-design-add="' + (basic ? shape.id : 'rectangle') +
        '" data-shape="' + (basic ? '' : shape.id) + '" aria-label="' + e(shape.label) +
        '" title="' + e(shape.label) + '"><span class="shape-menu-preview" aria-hidden="true">' +
        PoyObjects.svg({shape: shape.id, color: '#241816', filled: false}) + '</span></button>';
    }).join('') +
    '<fieldset id="shape-style"><legend>Nova forma</legend><label>Cor da forma <input type="color" name="color" value="#f4e6cc"></label>' +
    '<label><input type="checkbox" name="filled" checked> Com preenchimento</label></fieldset>' +
    '<h2>Histórico</h2><button type="button" id="design-undo">Desfazer</button><button type="button" id="design-redo">Refazer</button><h2>Camadas</h2><div id="design-layers"></div></div>'
    );
  if (isBook) {
    sidebar.insertAdjacentHTML('afterbegin',
      '<nav class="design-sections" aria-label="Partes do livro"><button type="button" data-design-section="cover" aria-controls="cover-tools">Editar capa</button><button type="button" id="edit-spine">Editar lombada</button><button type="button" data-design-section="design">Editar p\u00e1ginas</button></nav>' +
      '<section id="cover-tools" hidden><h2>Cor da capa</h2><div class="cover-swatches" role="group" aria-label="Cor da capa">' +
      bookPalette.map(([color, title]) => '<button type="button" class="cover-swatch" data-cover-color="' +
        color + '" aria-label="' + title + '" title="' + title + '" style="--swatch:' + color + '"></button>').join('') +
      '</div><h2>Detalhes da capa</h2><div class="cover-details">' +
      coverDetails.map(({label}, index) => '<button type="button" data-cover-detail="' + index + '">' +
        label + '</button>').join('') + '</div></section>'
      );
    sidebar.querySelector('#edit-spine').onclick = editBookSpine;
    sidebar.querySelectorAll('[data-design-section]').forEach(button => button.onclick = () => {
      editorCache.designHistories[editorCache.designMode] = {
        undo: designUndo,
        redo: designRedo
      };
      editorCache.designMode = button.dataset.designSection;
      const saved = editorCache.designHistories[editorCache.designMode];
      designUndo = saved?.undo || [];
      designRedo = saved?.redo || [];
      designSelection = null;
      renderDesigner();
    });
  }
  const fields = document.querySelector('#editor-fields');
  fields.insertAdjacentHTML('beforebegin',
    '<div class="design-background"><label for="design-background">Cor da página</label><input id="design-background" type="color" value="' +
    designColor(activeDesign().background) + '"></div><div id="design-inspector"></div>');
  const shapeStyle = document.querySelector('#shape-style');
  const {color, filled} = shapeStyle.elements;
  shapeStyle.onchange = event => {
    color.defaultValue = color.value;
    filled.defaultChecked = filled.checked;
    const [item, extra] = selectedDesignObjects();
    if (extra || !PoyObjects.findShape(item?.type)) return;
    designSnapshot();
    const input = event.target;
    item[input.name] = input === filled ? filled.checked : color.value;
    designChanged();
    renderDesigner();
  };
  document.querySelectorAll('[data-design-add]').forEach(button => button.onclick = () => {
    designSnapshot();
    const type = button.dataset.designAdd;
    const item = {
      id: uid(),
      type,
      shape: button.dataset.shape || '',
      x: 80,
      y: 100,
      width: type === 'text' ? 300 : 180,
      height: type === 'text' ? 90 : 180,
      rotation: 0,
      color: type === 'text' ? '#2b201d' : color.value,
      fontSize: 32,
      font: 'sans',
      align: 'left',
      bold: false,
      text: '',
      placeholder: 'Escreva aqui'
    };
    if (type !== 'text') item.filled = filled.checked;
    activeDesign().elements.push(item);
    designSelection = item.id;
    atelierTool = 'select';
    designChanged();
    renderDesigner();
    if (type === 'text') document.querySelector('#design-sheet [data-design-id="' + item.id + '"]')?.focus();
  });
  document.querySelector('#design-background').oninput = event => {
    designSnapshot();
    activeDesign().background = event.target.value;
    designChanged();
    renderDesigner();
  };
  document.querySelectorAll('[data-cover-color]').forEach(button => button.onclick = () => {
    if (editorCache.designMode !== 'cover' || activeDesign().background === button.dataset.coverColor) return;
    designSnapshot();
    activeDesign().background = button.dataset.coverColor;
    designChanged();
    renderDesigner();
  });
  document.querySelectorAll('[data-cover-detail]').forEach(button => button.onclick = () => {
    if (editorCache.designMode !== 'cover') return;
    const design = activeDesign();
    const color = ['#fffdfd', '#ef3b2d', '#ffffff'].includes(designColor(design.background).toLowerCase()) ?
      '#570900' : '#fffdfd';
    const elements = coverDetails[Number(button.dataset.coverDetail)].shapes.map(
      ([x, y, width, height, type = 'rectangle']) => ({
        id: uid(), type, x, y, width, height, color, rotation: 0, fontSize: 24
      })
    );
    designSnapshot();
    design.elements.push(...elements);
    designSelection = elements[0].id;
    designSelectionIds = new Set(elements.map(item => item.id));
    atelierTool = 'select';
    designChanged();
    renderDesigner();
  });
  for (const [id, from, to] of [
      ['design-undo', designUndo, designRedo],
      ['design-redo', designRedo, designUndo]
    ]) document.getElementById(id).onclick = () => {
    // As listas são consultadas novamente porque uma alteração limpa o refazer.
    const source = id === 'design-undo' ? designUndo : designRedo,
      destination = id === 'design-undo' ? designRedo : designUndo;
    if (!source.length) return;
    destination.push(JSON.stringify(activeDesign()));
    replaceActiveDesign(JSON.parse(source.pop()));
    designSelection = null;
    designChanged();
    renderDesigner();
  };
  renderDesigner();
}

function renderSinglePageDesigner() {
  const target = document.querySelector('#live-preview');
  if (!target || !editorCache?.design) return;
  document.querySelectorAll('[data-design-section]').forEach(button => button.setAttribute('aria-pressed',
    String(button.dataset.designSection === editorCache.designMode)));
  const cover = editorCache.designMode === 'cover';
  document.querySelector('.design-background').hidden = cover;
  const coverTools = document.querySelector('#cover-tools');
  if (coverTools) coverTools.hidden = !cover;
  document.querySelectorAll('[data-cover-color]').forEach(button => button.setAttribute('aria-pressed',
    String(button.dataset.coverColor === designColor(activeDesign().background).toLowerCase())));
  target.innerHTML = designMarkup(activeDesign(), true);
  const sheet = document.querySelector('#design-sheet');
  sheet.querySelectorAll('[data-design-id]').forEach(node => {
    const item = activeDesign().elements.find(element => element.id === node.dataset.designId);
    if (!['text', 'postit'].includes(item?.type)) return;
    const prompts = ['Escreva aqui', 'Escreve aqui…', 'Escreva aqui…', 'Uma pequena memória…', 'Une petite pensée…'];
    if (prompts.includes(item.text)) {
      item.placeholder = item.text;
      item.text = '';
      node.textContent = '';
    }
    node.setAttribute('data-placeholder', item.placeholder || (item.type === 'postit' ? 'Escreve aqui…' : 'Escreva aqui'));
    node.contentEditable = 'plaintext-only';
    node.setAttribute('role', 'textbox');
    node.setAttribute('aria-multiline', 'true');
    node.setAttribute('aria-label', item.type === 'postit' ? 'Texto do post-it' : cover ? 'Texto da capa' : 'Texto da página');
    node.title = 'Clica no texto para escrever. Clica e arrasta no contorno para mover.';
    node.onbeforeinput = () => designSnapshot();
    node.oninput = () => {
      item.text = node.innerText;
      designChanged();
      document.querySelector('#design-undo').disabled = !designUndo.length;
      document.querySelector('#design-redo').disabled = !designRedo.length;
      const input = document.querySelector('#design-inspector [data-property="text"]');
      if (input && designSelection === item.id) input.value = item.text;
      renderDesignLayers();
    };
  });
  sheet.querySelectorAll('audio').forEach(audio => {
    audio.onpointerdown = event => event.stopPropagation();
    audio.onkeydown = event => event.stopPropagation();
  });
  let moveReady = null;
  let hoveredEdge = null;
  const clearEdge = () => {
    hoveredEdge?.classList.remove('design-move-edge');
    hoveredEdge = null;
  };
  sheet.onpointerleave = clearEdge;
  sheet.onpointermove = event => {
    const node = event.target.closest('[data-design-id]');
    const edge = node && isDesignObjectEdge(event, node) ? node : null;
    if (edge === hoveredEdge) return;
    clearEdge();
    hoveredEdge = edge;
    hoveredEdge?.classList.add('design-move-edge');
  };
  sheet.ondblclick = event => {
    if (sheet.classList.contains('drawing')) return;
    const node = event.target.closest('[data-design-id]');
    if (!node || node.isContentEditable || !isDesignObjectEdge(event, node)) return;
    event.preventDefault();
    moveReady = node;
  };
  sheet.onpointerdown = event => {
    if (event.button !== 0) return;
    const node = event.target.closest('[data-design-id]');
    const ready = moveReady === node;
    moveReady = null;
    if (!node) {
      beginDesignMarquee(event, sheet);
      return;
    }
    const id = node.dataset.designId;
    const ids = new Set(selectedDesignObjects().map(item => item.id));
    if (event.shiftKey) {
      if (ids.has(id)) ids.delete(id); else ids.add(id);
      designSelectionIds = ids;
      designSelection = [...ids].at(-1) || null;
    } else if (!ids.has(id)) {
      designSelection = id;
      designSelectionIds = new Set([id]);
    }
    renderDesignInspector();
    renderDesignLayers();
    renderPhotoHandles();
    if (!designSelectionIds.has(id)) return;
    if (!isDesignObjectEdge(event, node)) return;
    event.preventDefault();
    if (!node.isContentEditable) node.focus({ preventScroll: true });
    if ((node.isContentEditable || ready) && !event.shiftKey) {
      beginDesignMove(event, sheet, node, selectedDesignObjects());
    }
  };
  sheet.onkeydown = event => {
    const node = event.target.closest('[data-design-id]');
    const direction = { ArrowLeft: [-1, 0], ArrowRight: [1, 0], ArrowUp: [0, -1], ArrowDown: [0, 1] }[event.key];
    if (node && direction && (!node.isContentEditable || event.altKey)) {
      const members = selectedDesignObjects();
      if (!members.some(item => item.id === node.dataset.designId)) return;
      event.preventDefault();
      const step = event.shiftKey ? 10 : 1;
      const origins = members.map(item => ({ ...item }));
      designSnapshot();
      moveDesignObjects(members, origins, selectionBounds(origins), direction[0] * step, direction[1] * step);
      designChanged();
      renderDesignInspector();
      document.querySelector('#design-undo').disabled = false;
      document.querySelector('#design-redo').disabled = true;
      return;
    }
    if (node?.isContentEditable) {
      if ((event.ctrlKey || event.metaKey) && event.key.toLowerCase() === 'z') {
        event.preventDefault();
        document.querySelector(event.shiftKey ? '#design-redo' : '#design-undo').click();
      }
      return;
    }
    if (node && (event.key === 'Enter' || event.key === ' ')) {
      event.preventDefault();
      designSelection = node.dataset.designId;
      renderDesigner();
    }
  };
  document.querySelector('#design-background').value = designColor(activeDesign().background);
  document.querySelectorAll('[data-page-pattern]').forEach(button => button.setAttribute('aria-pressed',
    String(button.dataset.pagePattern === pagePattern(activeDesign().pattern))));
  document.querySelector('#design-undo').disabled = !designUndo.length;
  document.querySelector('#design-redo').disabled = !designRedo.length;
  renderDesignInspector();
  renderDesignLayers();
  renderPhotoHandles();
}

function renderDesignLayers() {
  const target = document.querySelector('#design-layers');
  target.innerHTML = activeDesign().elements.slice().reverse().map(item =>
    '<button type="button" data-layer="' + e(item.id) + '" aria-pressed="' + selectedDesignObjects().some(selected => selected.id === item.id) +
    '">' + e(['text', 'photo', 'audio'].includes(item.type) ? item.text.slice(0, 22) : PoyObjects.findShape(item.shape)?.label || (item.type ===
      'ellipse' ? 'Elipse' : 'Retângulo')) + '</button>').join('') || '<p>Sem elementos</p>';
  target.querySelectorAll('[data-layer]').forEach(button => button.onclick = event => {
    const ids = new Set(selectedDesignObjects().map(item => item.id));
    if (event.shiftKey) {
      if (ids.has(button.dataset.layer)) ids.delete(button.dataset.layer); else ids.add(button.dataset.layer);
    } else { ids.clear(); ids.add(button.dataset.layer); }
    designSelectionIds = ids;
    designSelection = [...ids].at(-1) || null;
    renderDesigner();
  });
}

function renderDesignInspector() {
  const target = document.querySelector('#design-inspector'),
    item = activeDesign().elements.find(el => el.id === designSelection);
  const selected = selectedDesignObjects();
  const shape = selected.length === 1 && PoyObjects.findShape(selected[0].type) ? selected[0] : null;
  const shapeStyle = document.querySelector('#shape-style');
  const {color, filled} = shapeStyle.elements;
  shapeStyle.querySelector('legend').textContent = shape ? 'Forma selecionada' : 'Nova forma';
  color.value = shape ? designColor(shape.color) : color.defaultValue;
  filled.checked = shape ? shape.filled !== false : filled.defaultChecked;
  document.querySelector('#atelier-photo-options')?.replaceChildren();
  if (selected.length > 1) {
    target.innerHTML = '<h3>' + selected.length + ' objetos selecionados</h3><p>Para mover o conjunto, arrasta pelo contorno de uma caixa de texto ou faz duplo clique no contorno de outro objeto e depois arrasta. Usa os cantos azuis para ajustar o tamanho. Delete elimina a seleção.</p>';
    return;
  }
  if (!item) {
    target.innerHTML = '';
    return;
  }
  const numeric = (key, label, max) => '<label>' + label + '<input data-property="' + key +
    '" type="number" min="' + (key === 'rotation' ? -180 : key === 'width' || key === 'height' || key ===
      'fontSize' ? 1 : 0) + '" max="' + max + '" value="' + item[key] + '"></label>';
  const colorField = (key, label, value) => '<label>' + label +
    '<input type="color" data-property="' + key + '" value="' + designColor(value) + '"></label>';
  const colorLabel = {
    text: 'Cor do texto', postit: 'Cor do papel', stroke: 'Cor do traço',
    tape: 'Cor da fita', clip: 'Cor do clipe'
  }[item.type];
  const colors = (colorLabel ? colorField('color', colorLabel, item.color) : '') +
    (item.type === 'postit' ? colorField('textColor', 'Cor do texto', item.textColor ||
      (PoyObjects.find(item.objectStyle) ? '#3f3c33' : '#4e4634')) : '');
  target.innerHTML = '<h3>Elemento selecionado</h3>' + (colors ? '<div class="design-grid">' + colors + '</div>' : '') +
    '<div class="design-grid">' + numeric('x', 'X', 600) +
    numeric('y', 'Y', 840) + numeric('width', 'Largura', 600) + numeric('height', 'Altura', 840) + numeric(
      'rotation', 'Rotação', 180) + '</div>' + (['text', 'postit', 'sticker'].includes(item.type) ?
      '<label>Texto<textarea data-property="text" maxlength="3000">' + e(item.text) + '</textarea></label>' +
      numeric('fontSize', 'Tamanho do texto', 160) +
      '<label>Alinhamento<select data-property="align">' + [
        ['left', 'Esquerda'],
        ['center', 'Centro'],
        ['right', 'Direita']
      ].map(([value, label]) => '<option value="' + value + '" ' + (item.align === value ? 'selected' : '') +
        '>' + label + '</option>').join('') +
      '</select></label><label><input type="checkbox" data-property="bold" ' + (item.bold ? 'checked' : '') +
      '> Negrito</label>' : '') +
    '<div class="design-operations"><button type="button" data-operation="duplicate">Duplicar</button><button type="button" data-operation="front">Trazer para a frente</button><button type="button" data-operation="back">Enviar para trás</button><button type="button" data-operation="delete">Eliminar</button></div>';
  target.querySelectorAll('[data-property]').forEach(input => input.onchange = () => {
    designSnapshot();
    const key = input.dataset.property;
    item[key] = input.type === 'number' ? designNumber(input.value, Number(input.min), Number(input
      .max)) : input.type === 'checkbox' ? input.checked : input.value;
    item.x = Math.min(item.x, 600 - item.width);
    item.y = Math.min(item.y, 840 - item.height);
    designChanged();
    renderDesigner();
  });
  target.querySelectorAll('[data-operation]').forEach(button => button.onclick = () => {
    designSnapshot();
    const elements = activeDesign().elements,
      index = elements.indexOf(item);
    if (button.dataset.operation === 'duplicate') {
      const copy = {
        ...item,
        id: uid(),
        x: Math.min(item.x + 20, 600 - item.width),
        y: Math.min(item.y + 20, 840 - item.height)
      };
      elements.push(copy);
      designSelection = copy.id;
    } else {
      elements.splice(index, 1);
      if (button.dataset.operation === 'front') elements.push(item);
      if (button.dataset.operation === 'back') elements.unshift(item);
      if (button.dataset.operation === 'delete') designSelection = null;
    }
    designChanged();
    renderDesigner();
  });
  renderMediaInspector(target, item);
}
