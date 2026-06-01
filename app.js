const books = [
  { id: 1, title: "Arkitektura e Heshtjes", author: "Mira Dervishi", genre: "Ese", year: 2025, rating: 4.9, status: "I lire", lang: "SQ", tags: ["filozofi", "qytet", "art"], colors: ["#7a1f33", "#263f75"] },
  { id: 2, title: "Atlas i Detit te Brendshem", author: "Aron Kodra", genre: "Roman", year: 2024, rating: 4.8, status: "Rezervuar", lang: "SQ", tags: ["aventura", "magji", "familje"], colors: ["#176b6b", "#15120f"] },
  { id: 3, title: "Kodiku i Drites", author: "Elira Noka", genre: "Histori", year: 2022, rating: 4.6, status: "I lire", lang: "SQ", tags: ["mesjete", "arkiv", "shqiperi"], colors: ["#c79a3b", "#7a1f33"] },
  { id: 4, title: "Makina qe Enderronte", author: "Noel Vata", genre: "Shkence", year: 2026, rating: 4.7, status: "Vetem dixhital", lang: "EN", tags: ["AI", "teknologji", "etike"], colors: ["#263f75", "#176b6b"] },
  { id: 5, title: "Nata e Kaligrafeve", author: "Sara Prifti", genre: "Mister", year: 2023, rating: 4.5, status: "I lire", lang: "SQ", tags: ["krim", "art", "sekret"], colors: ["#15120f", "#62764c"] },
  { id: 6, title: "Ekonomia e Imagjinates", author: "Dion Marku", genre: "Biznes", year: 2025, rating: 4.4, status: "I lire", lang: "EN", tags: ["startup", "kreativitet", "strategji"], colors: ["#62764c", "#c79a3b"] },
  { id: 7, title: "Femijet e Yjeve", author: "Lena Basha", genre: "Femije", year: 2021, rating: 4.9, status: "I lire", lang: "SQ", tags: ["fantazi", "femije", "qiell"], colors: ["#176b6b", "#c79a3b"] },
  { id: 8, title: "Manuali i Restaurimit", author: "Besnik Hoxha", genre: "Art", year: 2020, rating: 4.3, status: "Vetem dixhital", lang: "SQ", tags: ["pikture", "muze", "teknike"], colors: ["#7a1f33", "#62764c"] }
];

const events = [
  { title: "Nata e poezise urbane", date: "2026-06-08", description: "Lexime live, muzike ambientale dhe mikrofon i hapur.", color: "#7a1f33" },
  { title: "Masterclass: Arkiva Dixhitale", date: "2026-06-13", description: "Si skanohen, tagohen dhe ruhen dokumentet e rralla.", color: "#176b6b" },
  { title: "Klubi i Romanit Ballkanik", date: "2026-06-18", description: "Diskutim i moderuar me rekomandime nga lexuesit.", color: "#263f75" },
  { title: "Laboratori i Femijeve", date: "2026-06-22", description: "Tregime, ilustrim dhe punetori kreative per mosha 7-12.", color: "#62764c" }
];

const state = {
  reservations: JSON.parse(localStorage.getItem("strazimiriReservations") || "[]"),
  favorites: JSON.parse(localStorage.getItem("strazimiriFavorites") || "[]"),
  activities: JSON.parse(localStorage.getItem("strazimiriActivities") || "[]"),
  customEvents: JSON.parse(localStorage.getItem("strazimiriEvents") || "[]"),
  readerFont: Number(localStorage.getItem("strazimiriReaderFont") || 18)
};

const $ = (selector) => document.querySelector(selector);
const $$ = (selector) => [...document.querySelectorAll(selector)];

function saveState() {
  localStorage.setItem("strazimiriReservations", JSON.stringify(state.reservations));
  localStorage.setItem("strazimiriFavorites", JSON.stringify(state.favorites));
  localStorage.setItem("strazimiriActivities", JSON.stringify(state.activities.slice(0, 12)));
  localStorage.setItem("strazimiriEvents", JSON.stringify(state.customEvents));
  localStorage.setItem("strazimiriReaderFont", String(state.readerFont));
}

function toast(message) {
  const node = $("#toast");
  node.textContent = message;
  node.classList.add("show");
  clearTimeout(window.toastTimer);
  window.toastTimer = setTimeout(() => node.classList.remove("show"), 2800);
}

function logActivity(text) {
  state.activities.unshift({ text, time: new Date().toLocaleString("sq-AL", { dateStyle: "short", timeStyle: "short" }) });
  saveState();
  renderDashboard();
}

function initFilters() {
  const genres = [...new Set(books.map((book) => book.genre))].sort();
  $("#genreFilter").insertAdjacentHTML("beforeend", genres.map((genre) => `<option value="${genre}">${genre}</option>`).join(""));
}

function filteredBooks() {
  const query = $("#searchInput").value.trim().toLowerCase();
  const genre = $("#genreFilter").value;
  const status = $("#statusFilter").value;
  const sort = $("#sortBooks").value;

  return books
    .filter((book) => {
      const haystack = `${book.title} ${book.author} ${book.genre} ${book.lang} ${book.tags.join(" ")}`.toLowerCase();
      return (!query || haystack.includes(query)) && (genre === "all" || book.genre === genre) && (status === "all" || book.status === status);
    })
    .sort((a, b) => {
      if (sort === "year") return b.year - a.year;
      if (sort === "title") return a.title.localeCompare(b.title);
      return b.rating - a.rating;
    });
}

function renderBooks() {
  const grid = $("#bookGrid");
  const list = filteredBooks();
  grid.innerHTML = list.map((book) => {
    const reserved = state.reservations.includes(book.id);
    const favorite = state.favorites.includes(book.id);
    return `
      <article class="book-card">
        <div class="cover" style="--cover-a:${book.colors[0]};--cover-b:${book.colors[1]}">
          <strong>${book.title}</strong>
          <span>${book.author} · ${book.year}</span>
        </div>
        <div class="book-body">
          <div>
            <h3>${book.title}</h3>
            <p>${book.author}</p>
          </div>
          <div class="book-meta">
            <span class="chip">${book.genre}</span>
            <span class="chip">${book.lang}</span>
            <span class="chip">★ ${book.rating}</span>
            <span class="chip">${book.status}</span>
          </div>
          <div class="book-actions">
            <button class="btn primary reserve-btn" data-id="${book.id}">${reserved ? "Hiq rezervimin" : "Rezervo"}</button>
            <button class="icon-btn fav-btn" data-id="${book.id}" aria-label="Shto ne favorit">${favorite ? "♥" : "♡"}</button>
          </div>
        </div>
      </article>`;
  }).join("");

  if (!list.length) {
    grid.innerHTML = `<p class="mini-item">Nuk u gjet asnje liber me keto filtra.</p>`;
  }
}

function renderReservations() {
  const node = $("#reservationList");
  if (!state.reservations.length) {
    node.innerHTML = `<div class="mini-item">Lista eshte bosh.</div>`;
  } else {
    node.innerHTML = state.reservations.map((id) => {
      const book = books.find((item) => item.id === id);
      return `<div class="mini-item"><strong>${book.title}</strong><br><small>${book.author}</small></div>`;
    }).join("");
  }
  $("#heroBooks").textContent = books.length;
  $("#heroSeats").textContent = 64 - state.reservations.length;
}

function updateSmartPick(bookId) {
  const selected = books.find((book) => book.id === bookId) || books[0];
  const pick = books.find((book) => book.id !== selected.id && (book.genre === selected.genre || book.tags.some((tag) => selected.tags.includes(tag)))) || books.find((book) => book.id !== selected.id);
  $("#smartPick").textContent = `Nese te pelqen "${selected.title}", provo "${pick.title}" nga ${pick.author}.`;
}

function renderEvents() {
  const list = [...events, ...state.customEvents].sort((a, b) => new Date(a.date) - new Date(b.date));
  $("#eventTimeline").innerHTML = list.map((event) => `
    <article class="event-card" style="--event-color:${event.color || "#7a1f33"}">
      <time datetime="${event.date}">${new Date(event.date).toLocaleDateString("sq-AL", { day: "2-digit", month: "long", year: "numeric" })}</time>
      <div>
        <h3>${event.title}</h3>
        <p>${event.description}</p>
      </div>
      <button class="btn compact event-join" data-title="${event.title}">Merr pjese</button>
    </article>
  `).join("");
}

function renderDashboard() {
  $("#metricReservations").textContent = state.reservations.length;
  $("#metricFavorites").textContent = state.favorites.length;
  $("#metricEvents").textContent = events.length + state.customEvents.length;
  $("#metricCapacity").textContent = `${Math.max(18, 82 - state.reservations.length * 4)}%`;
  $("#activityFeed").innerHTML = state.activities.length
    ? state.activities.map((item) => `<div class="feed-item"><strong>${item.time}</strong><br>${item.text}</div>`).join("")
    : `<div class="feed-item">Ende nuk ka aktivitet.</div>`;
}

function renderAll() {
  renderBooks();
  renderReservations();
  renderEvents();
  renderDashboard();
}

function bindActions() {
  $(".menu-toggle").addEventListener("click", () => $(".nav").classList.toggle("open"));
  $$(".nav a").forEach((link) => link.addEventListener("click", () => $(".nav").classList.remove("open")));
  $$("[data-jump]").forEach((button) => button.addEventListener("click", () => document.getElementById(button.dataset.jump).scrollIntoView()));

  ["searchInput", "genreFilter", "statusFilter", "sortBooks"].forEach((id) => {
    document.getElementById(id).addEventListener("input", renderBooks);
  });

  $("#bookGrid").addEventListener("click", (event) => {
    const reserve = event.target.closest(".reserve-btn");
    const fav = event.target.closest(".fav-btn");
    if (reserve) {
      const id = Number(reserve.dataset.id);
      const book = books.find((item) => item.id === id);
      state.reservations = state.reservations.includes(id)
        ? state.reservations.filter((item) => item !== id)
        : [...state.reservations, id];
      updateSmartPick(id);
      logActivity(`U perditesua rezervimi per "${book.title}".`);
      toast("Rezervimet u perditesuan.");
      saveState();
      renderAll();
    }
    if (fav) {
      const id = Number(fav.dataset.id);
      state.favorites = state.favorites.includes(id)
        ? state.favorites.filter((item) => item !== id)
        : [...state.favorites, id];
      logActivity("Lista e librave favorit u perditesua.");
      saveState();
      renderAll();
    }
  });

  $("#clearLibrary").addEventListener("click", () => {
    state.reservations = [];
    state.favorites = [];
    logActivity("U pastruan rezervimet dhe favoritet.");
    saveState();
    renderAll();
    toast("Zgjedhjet u pastruan.");
  });

  $("#checkoutBtn").addEventListener("click", () => {
    if (!state.reservations.length) return toast("Shto te pakten nje liber per rezervim.");
    logActivity(`U konfirmuan ${state.reservations.length} rezervime librash.`);
    toast("Rezervimi u konfirmua. Do te marresh njoftim ne email.");
  });

  $("#bookingForm").addEventListener("submit", (event) => {
    event.preventDefault();
    const data = new FormData(event.currentTarget);
    logActivity(`${data.get("name")} rezervoi ${data.get("room")} me ${data.get("date")} ora ${data.get("time")}.`);
    event.currentTarget.reset();
    toast("Ambienti u rezervua me sukses.");
  });

  $("#newsletterForm").addEventListener("submit", (event) => {
    event.preventDefault();
    logActivity("U shtua nje abonent i ri ne newsletter.");
    event.currentTarget.reset();
    toast("Je regjistruar ne listen mujore.");
  });

  $("#memberForm").addEventListener("submit", (event) => {
    event.preventDefault();
    closeModals();
    logActivity("U aktivizua nje anetaresim i ri.");
    toast("Anetaresimi u aktivizua.");
  });

  $("#eventForm").addEventListener("submit", (event) => {
    event.preventDefault();
    const data = new FormData(event.currentTarget);
    state.customEvents.push({
      title: data.get("title"),
      date: data.get("date"),
      description: data.get("description"),
      color: "#7a1f33"
    });
    saveState();
    closeModals();
    event.currentTarget.reset();
    renderAll();
    logActivity("U shtua nje event i propozuar nga komuniteti.");
    toast("Eventi u shtua ne kalendar.");
  });

  $("#eventTimeline").addEventListener("click", (event) => {
    const button = event.target.closest(".event-join");
    if (!button) return;
    logActivity(`Pjesemarrje e regjistruar: ${button.dataset.title}.`);
    toast("Pjesemarrja u regjistrua.");
  });

  $$("[data-open]").forEach((button) => button.addEventListener("click", () => openModal(button.dataset.open)));
  $$(".close-modal").forEach((button) => button.addEventListener("click", closeModals));
  $$(".modal").forEach((modal) => modal.addEventListener("click", (event) => {
    if (event.target === modal) closeModals();
  }));

  $("#fontMinus").addEventListener("click", () => setReaderFont(state.readerFont - 1));
  $("#fontPlus").addEventListener("click", () => setReaderFont(state.readerFont + 1));
  $("#contrastToggle").addEventListener("click", () => $("#readerText").classList.toggle("high-contrast"));
  $("#readerNote").value = localStorage.getItem("strazimiriReaderNote") || "";
  $("#readerNote").addEventListener("input", (event) => localStorage.setItem("strazimiriReaderNote", event.target.value));

  $("#exportBtn").addEventListener("click", () => {
    const report = [
      "Raport Biblioteka Strazimiri",
      `Rezervime: ${state.reservations.length}`,
      `Favorit: ${state.favorites.length}`,
      `Evente: ${events.length + state.customEvents.length}`,
      `Aktivitete: ${state.activities.length}`
    ].join("\n");
    navigator.clipboard?.writeText(report);
    toast("Raporti u kopjua ne clipboard.");
  });

  $$(".floor-map button").forEach((button) => button.addEventListener("click", () => {
    const info = {
      Arkiv: "Arkivi ruan koleksione te rralla, mikrofilma dhe dokumente historike.",
      Lexim: "Zona e leximit ka ndricim te ngrohte, vende individuale dhe qetesi absolute.",
      Femije: "Kendi i femijeve ofron tregime, lojera edukative dhe punetori kreative.",
      Media: "Studio multimedia ka pajisje audio, video dhe terminale dixhitale.",
      Kafe: "Kafeja eshte zone sociale per biseda, rekomandime dhe pushime te shkurtra."
    };
    $("#zoneInfo").textContent = info[button.dataset.zone];
  }));
}

function openModal(id) {
  document.getElementById(id).classList.add("show");
  document.getElementById(id).setAttribute("aria-hidden", "false");
}

function closeModals() {
  $$(".modal").forEach((modal) => {
    modal.classList.remove("show");
    modal.setAttribute("aria-hidden", "true");
  });
}

function setReaderFont(size) {
  state.readerFont = Math.min(28, Math.max(14, size));
  $("#readerText").style.fontSize = `${state.readerFont}px`;
  saveState();
}

function setTodayMinDate() {
  const today = new Date().toISOString().slice(0, 10);
  $$('input[type="date"]').forEach((input) => {
    input.min = today;
    if (!input.value) input.value = today;
  });
}

initFilters();
bindActions();
setTodayMinDate();
setReaderFont(state.readerFont);
renderAll();
