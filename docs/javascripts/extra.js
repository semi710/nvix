// Cmd/Ctrl+K opens search; Ctrl+J/N/K/P traverse results
document.addEventListener("keydown", (e) => {
  if (e.altKey) return;

  const key = e.key.toLowerCase();
  const search = document.querySelector("#__search");

  if (e.ctrlKey && !e.metaKey && search?.checked && ["j", "n", "k", "p"].includes(key)) {
    e.preventDefault();
    e.stopImmediatePropagation();
    const links = [...document.querySelectorAll(".md-search-result :not(details) > [href], .md-search-result summary, .md-search-result details[open] [href]")];
    if (!links.length) return;

    // Continue from the keyboard-selected result, never the input or a mouse-hovered card
    const focused = links.indexOf(document.activeElement.closest(".md-search-result__link, summary"));
    const direction = key === "j" || key === "n" ? 1 : -1;
    const current = focused >= 0 ? focused : direction > 0 ? -1 : 0;
    const next = links[(current + direction + links.length) % links.length];
    next.focus({ preventScroll: true });
    next.scrollIntoView({ block: "nearest" });
    return;
  }

  if ((e.metaKey || e.ctrlKey) && key === "k") {
    e.preventDefault();
    if (search && !search.checked) {
      search.checked = true;
      search.dispatchEvent(new Event("change", { bubbles: true }));
    }
    requestAnimationFrame(() => document.querySelector(".md-search__input")?.focus());
  }
}, true);

document.addEventListener("DOMContentLoaded", () => {
  const input = document.querySelector(".md-search__input");
  if (input) input.placeholder = `Search (${navigator.platform.includes("Mac") ? "⌘K" : "Ctrl+K"})`;
});
