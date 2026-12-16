# LegendaryOS – strona

Strona projektu LegendaryOS napisana w **HackerScript** (`use <mode:website>`): statyczne `index.html` + `app.js`,
bez serwera i bez bundlera. Styl pixel-art w palecie PxDE, dwa języki (PL / EN), routing po `#hash`.

## Strony
`/` start · `/editions` For-Desktops / For-Servers / For-Phones (z opisem GSI) · `/pxde` · `/languages` · `/tools` · `/download` · `/about`

## Budowanie
```bash
# potrzebne: lua oraz hackerc (wydanie 0.7): https://github.com/HackerOS-Linux-System/HackerScript/releases
lua build.lua                # -> dist/ (minify + prerendering, jeśli jest node + jsdom)
SSR=0 lua build.lua          # bez prerenderingu
python3 -m http.server -d dist
node tests/smoke.js dist     # test dymny w jsdom: 8 tras x PL/EN (npm i jsdom)
```
Hosting: `.github/workflows/build.yml` buduje i wdraża na GitHub Pages (routing po `#`, więc nie trzeba przekierowań).

## Układ
| Plik | Zawartość |
|---|---|
| `cmd/main.hcs` | `head {}`, nagłówek, stopka, trasy, wybór języka |
| `cmd/util.hcs` | `tr()`, `pl()` / `en()`, komponenty: `card`, `btn`, `note`, `code`, `table`, `sec`… |
| `cmd/style.hcs` | cały CSS w blokach `style { }` |
| `cmd/home.hcs`, `editions.hcs`, `pxde.hcs`, `languages.hcs`, `tools.hcs`, `download.hcs`, `about.hcs` | po jednej stronie |
| `images/` | logo i obrazy (`build.lua` kopiuje je do `dist/images/`) |
| `cmd/fonts/` | czcionki (`build.lua` kopiuje je do `dist/fonts/`) |

## Jak edytować treść
Tekst wielojęzyczny: jedno zdanie na wywołanie, osobno dla każdego języka.
```
let p = p0(wrap, "")
pl(p, "Zdanie po polsku.")
en(p, "Sentence in English.")
```
Krótkie napisy (tytuły): `tx(parent, "h3", "", "Po polsku", "In English")`. Tabele: `rpl(tbody, "a|b|c")` / `ren(tbody, "a|b|c")`.
Adres organizacji GitHub jest w jednej zmiennej `github` w `cmd/util.hcs`.

## Dlaczego treść jest w kodzie, a nie w `data/*.json`
Nowsze źródła kompilatora mają `data_get` i reguły E0801–E0804 (linie ≤160 znaków, brak `"a" + "b"`, brak płaskich `mkobj`).
Wydanie 0.7 (`hackerc` z GitHub Releases) **nie ma** `data_get`. Kod strony spełnia reguły E080x, więc kompiluje się w obu.

## Status testów
- Zbudowane `hackerc 0.7`, wszystkie trasy w PL i EN uruchomione w jsdom bez błędów.
- Obejrzane w headless Chromium (desktop 1280 px, mobile 390 px).
- **Nie testowane:** Firefox / Safari, nowszy `hackerc` ze źródeł (sprawdzono tylko zgodność z regułami E080x ręcznie),
  kopiowanie kolorów (Clipboard API wymaga HTTPS), `--ssr` renderuje wersję angielską (język przeglądarki jsdom).

## Licencje
Kod: GPL-3.0 (plik `LICENSE`). Czcionki Pixelify Sans, Silkscreen: SIL OFL (`cmd/fonts/OFL-*.txt`).
