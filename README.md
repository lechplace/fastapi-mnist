# Wdrożenie modelu ML w chmurze — przewodnik krok po kroku

[![Open In Colab](https://colab.research.google.com/assets/colab-badge.svg)](https://colab.research.google.com/github/lechplace/fastapi-mnist/blob/main/notebooks/04_calosc_w_colab.ipynb) — całe ćwiczenie w przeglądarce, bez instalowania czegokolwiek: notebook 04 otwiera się w Google Colab prosto z GitHuba.

Ten przewodnik prowadzi Cię od pustego konta Google do działającej usługi w chmurze, która rozpoznaje odręcznie pisane cyfry.

Po kolei:

1. trenujesz model w Pythonie,
2. pakujesz go w kontener razem z małym API,
3. wdrażasz kontener na **Google Cloud Run**,
4. wysyłasz do usługi obraz cyfry przez internet i dostajesz odpowiedź.

**Czas:** orientacyjnie 60–90 minut. Najdłużej trwa pierwsza instalacja bibliotek i pierwsze wdrożenie.

**Koszt:** w bezpłatnym okresie próbnym — 0 zł. Szczegóły w sekcji [Ile to kosztuje](#ile-to-kosztuje).

---

## Co zbudujesz

```text
  Twój komputer                                   Google Cloud
 ─────────────────────────────                   ─────────────────────────────────────────────

  notebooks/01_trening_modelu.ipynb
              │  zapisuje
              ▼
  mnist_model.keras + app.py + Dockerfile
              │
              │  ./03_deploy.sh  ─────────────────►  Cloud Build        buduje obraz kontenera
              │  (gcloud run deploy --source .)       │
              │                                       ▼
              │                                   Artifact Registry  przechowuje obraz
              │                                       │
              │                                       ▼
              │                                   Cloud Run          uruchamia kontener
              │                                       │
  notebooks/02_odpytanie_uslugi.ipynb ◄── HTTPS ──────┘   https://mnist-api-….run.app
```


| Element                               | Rola                                                                |
| --------------------------------------- | --------------------------------------------------------------------- |
| `notebooks/01_trening_modelu.ipynb`   | trenuje model i zapisuje go do pliku `mnist_model.keras`            |
| `app.py`                              | usługa FastAPI: wczytuje model i odpowiada na zapytania            |
| `Dockerfile`                          | przepis na kontener z usługą                                      |
| Cloud Build                           | buduje kontener w chmurze — nie potrzebujesz Dockera na komputerze |
| Artifact Registry                     | przechowuje zbudowany kontener                                      |
| Cloud Run                             | uruchamia kontener i nadaje mu publiczny adres HTTPS                |
| `notebooks/02_odpytanie_uslugi.ipynb` | wysyła obraz do usługi i pokazuje odpowiedź                      |

## Zanim zaczniesz

> **Wolisz nic nie instalować?** Całe ćwiczenie zrobisz w przeglądarce, w Google Colab: [otwórz notebook 04 w Colabie](https://colab.research.google.com/github/lechplace/fastapi-mnist/blob/main/notebooks/04_calosc_w_colab.ipynb). Notebook instaluje gcloud, loguje Cię do Google Cloud (`gcloud auth login --no-launch-browser`), tworzy projekt, sprawdza usługę w Colabie, wdraża ją na Cloud Run, odpytuje i sprząta. Z listy niżej potrzebujesz wtedy tylko konta Google i karty płatniczej (kroki 1–2).

Potrzebujesz:

- komputera z macOS, Linuksem albo Windowsem,
- konta Google, najlepiej **prywatnego** (np. Gmail) — konta firmowe często mają blokady,
- konta na [github.com](https://github.com) — zalogujesz się na nie programem `gh`,
- karty płatniczej do weryfikacji konta — w okresie próbnym Google jej nie obciąża,
- około **3 GB** wolnego miejsca na dysku (Python, TensorFlow, Jupyter).

Polecenia z tego przewodnika wpisujesz w terminalu:

- **macOS** — aplikacja Terminal,
- **Linux** — dowolny terminal,
- **Windows** — **Git Bash**, który zainstalujesz razem z Gitem w [kroku 3](#krok-3-zainstaluj-programy). Skrypty `.sh` nie działają w zwykłym wierszu poleceń (cmd) ani w PowerShellu. PowerShella użyjesz tylko do instalacji programów.

## Spis kroków

Część A. Przygotuj Google Cloud (robisz raz):

- [Krok 1. Załóż konto Google Cloud](#krok-1-załóż-konto-google-cloud)
- [Krok 2. Włącz rozliczenia i ustaw alert budżetu](#krok-2-włącz-rozliczenia-i-ustaw-alert-budżetu)
- [Krok 3. Zainstaluj programy](#krok-3-zainstaluj-programy)
- [Krok 4. Zaloguj się w gcloud i gh](#krok-4-zaloguj-się-w-gcloud-i-gh)
- [Krok 5. Utwórz projekt i wybierz go](#krok-5-utwórz-projekt-i-wybierz-go)
- [Krok 6. Włącz usługi (API)](#krok-6-włącz-usługi-api)
- [Krok 7. Nadaj uprawnienia](#krok-7-nadaj-uprawnienia)

Część B. Model i wdrożenie:

- [Krok 8. Pobierz kod i przygotuj środowisko Pythona](#krok-8-pobierz-kod-i-przygotuj-środowisko-pythona)
- [Krok 9. Wytrenuj model (notebook 01)](#krok-9-wytrenuj-model-notebook-01)
- [Krok 10. Sprawdź usługę na swoim komputerze (opcjonalnie)](#krok-10-sprawdź-usługę-na-swoim-komputerze-opcjonalnie)
- [Krok 11. Wdróż usługę na Cloud Run](#krok-11-wdróż-usługę-na-cloud-run)
- [Krok 12. Odpytaj usługę (notebook 02)](#krok-12-odpytaj-usługę-notebook-02)
- [Krok 13. Wdróż nową wersję modelu](#krok-13-wdróż-nową-wersję-modelu)
- [Krok 14. Posprzątaj](#krok-14-posprzątaj)

**Dodatki:** [Ile to kosztuje](#ile-to-kosztuje) · [Gdy coś nie działa](#gdy-coś-nie-działa) · [Ściąga poleceń](#ściąga-poleceń) · [Dokumentacja techniczna](#dokumentacja-techniczna)

---

## Część A. Przygotuj Google Cloud

### Krok 1. Załóż konto Google Cloud

1. Nie masz konta Google? Załóż je na stronie [https://accounts.google.com/signup](https://accounts.google.com/signup).
2. Otwórz konsolę Google Cloud: [https://console.cloud.google.com](https://console.cloud.google.com).
3. Zaloguj się kontem Google.
4. Przy pierwszym wejściu wybierz kraj **Polska** i zaakceptuj warunki korzystania z usługi (*Terms of Service*).

Widzisz konsolę z paskiem wyszukiwania u góry? Konto jest gotowe.

> **Konto firmowe?** Administrator Twojej firmy mógł zablokować niektóre funkcje — na przykład publiczne usługi, których używamy w kroku 11. Na szkolenie użyj konta prywatnego.

### Krok 2. Włącz rozliczenia i ustaw alert budżetu

Cloud Run, Cloud Build i Artifact Registry działają tylko w projekcie z **kontem rozliczeniowym** (*billing account*). Dotyczy to także darmowych limitów — bez konta rozliczeniowego nie wdrożysz usługi.

#### 2a. Aktywuj bezpłatny okres próbny

Nowi użytkownicy dostają **300 USD** kredytu do wykorzystania w ciągu **90 dni**.

1. Wejdź na [https://cloud.google.com/free](https://cloud.google.com/free) i rozpocznij bezpłatny okres próbny. Możesz też kliknąć baner z ofertą okresu próbnego w konsoli.
2. Wybierz typ konta **Indywidualne** (*Individual*).
3. Podaj dane i kartę płatniczą.

Co warto wiedzieć:

- Google sprawdza kartę **blokadą autoryzacyjną**. To nie jest obciążenie — pieniądze nie znikają z konta.
- Okres próbny kończy się po 90 dniach albo po wykorzystaniu 300 USD, zależnie od tego, co nastąpi pierwsze.
- Po okresie próbnym Google **nie** obciąży karty automatycznie. Płatne konto musisz włączyć sam.
- Karty przedpłacone i wirtualne bywają odrzucane. Jeśli karta nie przejdzie, użyj innej.

**Okres próbny wykorzystałeś już wcześniej?** Utwórz zwykłe konto rozliczeniowe na stronie [https://console.cloud.google.com/billing](https://console.cloud.google.com/billing) (przycisk tworzenia konta) i dodaj kartę. Ćwiczenie kosztuje wtedy grosze — zobacz [Ile to kosztuje](#ile-to-kosztuje).

#### 2b. Ustaw alert budżetu (zalecane)

Alert wyśle Ci e-mail, gdy wydatki przekroczą ustaloną kwotę.

1. Wpisz w pasku wyszukiwania u góry konsoli **Budgets & alerts** (po polsku: budżety i alerty) i otwórz tę stronę.
2. Kliknij **Create budget** (Utwórz budżet).
3. Ustaw kwotę, na przykład **20 zł** albo jej równowartość w walucie Twojego konta.
4. Zostaw domyślne progi alertów (50%, 90%, 100%) i zapisz.

> **Uwaga:** budżet **nie zatrzymuje** usług. Tylko wysyła e-mail. Żeby przestać płacić, usuń zasoby ([krok 14](#krok-14-posprzątaj)).

### Krok 3. Zainstaluj programy

Potrzebujesz czterech programów:

- **gcloud** — sterujesz nim Google Cloud z terminala,
- **Git** — pobierzesz nim kod projektu; na Windowsie instaluje też terminal **Git Bash**,
- **uv** — instaluje Pythona i biblioteki projektu,
- **gh** (GitHub CLI) — obsługuje GitHuba z terminala.

**Windows** (winget w PowerShellu):

1. Otwórz PowerShell **zwykłym kliknięciem, nie jako administrator**. Wiersz powinien zaczynać się od `PS C:\Users\…`. Jeśli widzisz `PS C:\WINDOWS\system32`, to okno administratora: zamknij je i otwórz zwykłe.
2. Zainstaluj Gita, uv i gh. Wklej po jednej linii. Przy pierwszym użyciu winget zapyta o warunki źródła programów: wpisz `Y`. Gdy Windows zapyta o zgodę na zmiany, potwierdź.

```powershell
winget install --id Git.Git -e       # Git i terminal Git Bash
winget install --id astral-sh.uv -e  # uv: Python i biblioteki
winget install --id GitHub.cli -e    # gh: GitHub z terminala
```

3. Zamknij PowerShell i otwórz nowy, też zwykłym kliknięciem: stare okno nie widzi jeszcze uv. Teraz gcloud. Potrzebuje Pythona, a czysty Windows ma w jego miejscu tylko skrót do Sklepu Microsoft. Wtedy instalator gcloud kończy się błędem `Python was not found` i `Failed to install`. Dlatego najpierw Pythona instaluje uv, a zmienna `CLOUDSDK_PYTHON` wskazuje go gcloud:

```powershell
uv python install 3.12                                # Python 3.12 od uv
$py = uv python find 3.12                             # ścieżka do python.exe
setx CLOUDSDK_PYTHON $py                              # gcloud używa tego Pythona, na stałe
$env:CLOUDSDK_PYTHON = $py                            # i w tym oknie
winget install --id Google.CloudSDK -e --interactive  # gcloud z oknem instalatora
```

   `setx` wypisze `SUCCESS: Specified value was saved.` W oknie instalatora gcloud zostaw domyślne opcje i rodzaj instalacji *Single User* (tylko dla Ciebie). Na ostatnim ekranie odznacz uruchomienie `gcloud init`: logujesz się w kroku 4.
   - Nadal `Python was not found`: wszystkie cztery polecenia przed instalacją gcloud wykonaj jeszcze raz w jednym oknie PowerShella, potem znowu instalację.
   - Inny błąd: przeczytaj go w oknie instalatora. Najczęściej to brak połączenia z siecią albo blokada antywirusa. Gdy nie da się go obejść, użyj Cloud Shell (opis na końcu tego kroku).
4. Zamknij PowerShell. Od teraz pracujesz w **Git Bash** (menu Start → *Git Bash*).

**macOS** (z [Homebrew](https://brew.sh)):

```bash
xcode-select --install
brew install --cask gcloud-cli
brew install uv gh
```

`xcode-select` instaluje narzędzia Apple, w tym Gita. Nie masz Homebrew? Instalatory znajdziesz na stronach [gcloud](https://cloud.google.com/sdk/docs/install), [uv](https://docs.astral.sh/uv/getting-started/installation/) i [gh](https://cli.github.com).

**Linux:** zainstaluj Gita z pakietów dystrybucji (np. `sudo apt install git`), a gcloud, uv i gh według instrukcji na stronach [gcloud](https://cloud.google.com/sdk/docs/install), [uv](https://docs.astral.sh/uv/getting-started/installation/) i [gh](https://github.com/cli/cli/blob/trunk/docs/install_linux.md).

Zamknij terminal i otwórz nowy: stary nie widzi świeżo zainstalowanych programów. Sprawdź instalację:

```bash
git --version
gcloud --version
uv --version
gh --version
```

Każde polecenie pokaże numer wersji. Przy gcloud zobaczysz napis `Google Cloud SDK`.

> **Nie chcesz nic instalować?** Użyj **Cloud Shell** — terminala w przeglądarce. Kliknij ikonę `>_` (*Activate Cloud Shell*) w prawym górnym rogu konsoli. Cloud Shell ma już gcloud i git, a Ty jesteś w nim od razu zalogowany. Pomijasz więc kroki 3 i 4.
>
> W Cloud Shell wykonasz całą część A, pobierzesz repozytorium (`git clone` z kroku 8) i wdrożysz usługę (krok 11). Notebooki (kroki 9 i 12) uruchamiaj na swoim komputerze.

### Krok 4. Zaloguj się w gcloud i gh

#### 4a. gcloud

```bash
gcloud auth login
```

1. Otworzy się przeglądarka.
2. Wybierz konto Google z kroku 1.
3. Zezwól gcloud na dostęp (*Allow*).
4. Wróć do terminala. Zobaczysz komunikat `You are now logged in as ...`.

Sprawdź, kto jest zalogowany:

```bash
gcloud auth list
```

Aktywne konto jest oznaczone gwiazdką `*`.

> Przeglądarka się nie otworzyła, bo pracujesz na zdalnym serwerze? Wpisz `gcloud auth login --no-launch-browser`. Otwórz wyświetlony link na swoim komputerze i wklej otrzymany kod do terminala.

#### 4b. gh (GitHub)

```bash
gh auth login --web --git-protocol https
```

1. Na pytanie `Authenticate Git with your GitHub credentials? (Y/n)` naciśnij Enter, czyli „tak”. Od teraz `git push` też loguje się przez `gh`.
2. Terminal pokaże jednorazowy kod, np. `First copy your one-time code: 1A2B-3C4D`.
3. Naciśnij Enter. W przeglądarce otworzy się GitHub: wpisz kod i zgódź się na dostęp dla GitHub CLI.
4. Terminal potwierdzi: `✓ Logged in as TWOJA-NAZWA`.

| Opcja | Znaczenie |
| --- | --- |
| `--web` | logujesz się w przeglądarce, bez wklejania tokenu |
| `--git-protocol https` | Git łączy się z GitHubem przez adresy `https://…` |

Sprawdź, na jakie konto loguje się gh:

```bash
gh auth status
```

Zobaczysz `Logged in to github.com account TWOJA-NAZWA`. Hasła ani tokenu nie wpisujesz nigdzie ręcznie: gh zapisuje dostęp w systemowym schowku na hasła.

### Krok 5. Utwórz projekt i wybierz go

**Projekt** to „pudełko” na wszystko, co tworzysz w Google Cloud: usługi, uprawnienia i koszty. Każdy projekt ma identyfikator (*project ID*), który:

- jest unikalny w całym Google Cloud,
- ma od 6 do 30 znaków: małe litery, cyfry i myślniki,
- zaczyna się literą,
- nie da się go później zmienić.

#### 5a. Wymyśl identyfikator i zapisz go w zmiennej

```bash
export PROJECT_ID="mnist-twoje-imie-2026"   # zmień na własny
```

> Zmienna działa tylko w bieżącym oknie terminala. W nowym oknie wpisz `export PROJECT_ID=...` jeszcze raz.

#### 5b. Utwórz projekt

```bash
gcloud projects create "$PROJECT_ID" --name="Szkolenie MNIST"
```

Błąd `already in use`? Ktoś już zajął ten identyfikator. Wymyśl inny i wróć do kroku 5a.

> Wolisz klikać? Projekt utworzysz też na stronie [https://console.cloud.google.com/projectcreate](https://console.cloud.google.com/projectcreate).

#### 5c. Ustaw projekt jako domyślny

Od teraz wszystkie polecenia gcloud będą działać na tym projekcie:

```bash
gcloud config set project "$PROJECT_ID"
```

W repozytorium to samo robi skrypt `./00_set_project.sh "$PROJECT_ID"`.

#### 5d. Podepnij konto rozliczeniowe

Znajdź identyfikator swojego konta rozliczeniowego:

```bash
gcloud billing accounts list
```

Wynik wygląda mniej więcej tak:

```text
ACCOUNT_ID            NAME                OPEN  MASTER_ACCOUNT_ID
01ABCD-23EF45-6789GH  My Billing Account  True
```

Skopiuj wartość z kolumny `ACCOUNT_ID` i podepnij konto do projektu:

```bash
gcloud billing projects link "$PROJECT_ID" --billing-account=01ABCD-23EF45-6789GH
```

Sprawdź, czy rozliczenia są włączone:

```bash
gcloud billing projects describe "$PROJECT_ID" --format="value(billingEnabled)"
```

Musi się wyświetlić `True`.

#### 5e. Sprawdź konfigurację

```bash
gcloud config list
```

W sekcji `[core]` zobaczysz swoje konto (`account`) i projekt (`project`).

### Krok 6. Włącz usługi (API)

W nowym projekcie usługi Google Cloud są wyłączone. Potrzebujesz trzech:


| Usługa                                               | Do czego służy                                 |
| ------------------------------------------------------- | -------------------------------------------------- |
| Cloud Run (`run.googleapis.com`)                      | uruchamia kontener i nadaje mu adres HTTPS       |
| Cloud Build (`cloudbuild.googleapis.com`)             | buduje obraz kontenera z Twojego kodu, w chmurze |
| Artifact Registry (`artifactregistry.googleapis.com`) | przechowuje zbudowane obrazy                     |

Włącz je:

```bash
gcloud services enable \
    run.googleapis.com \
    cloudbuild.googleapis.com \
    artifactregistry.googleapis.com
```

W repozytorium to samo robi skrypt `./01_enable_apis.sh`.

Włączanie trwa zwykle 1–2 minuty. Sprawdź wynik:

```bash
gcloud services list --enabled | grep -E "run|cloudbuild|artifactregistry"
```

Zobaczysz trzy wiersze — po jednym dla każdej usługi.

Błąd ze słowami `Billing account ... is not found` albo `billing must be enabled`? Wróć do [kroku 5d](#5d-podepnij-konto-rozliczeniowe).

### Krok 7. Nadaj uprawnienia

Ty masz w swoim projekcie rolę właściciela (*Owner*), więc możesz wszystko. Uprawnień potrzebuje jednak **konto serwisowe** — konto „robota”, w imieniu którego Cloud Build buduje obraz.

Przy wdrożeniu z kodu źródłowego (`gcloud run deploy --source`) Cloud Build używa domyślnego konta serwisowego Compute Engine:

```text
NUMER_PROJEKTU-compute@developer.gserviceaccount.com
```

W nowych projektach to konto często nie ma żadnej roli. Wtedy budowanie kończy się błędem **403** — Cloud Build nie może odczytać Twojego kodu.

Nadaj mu rolę:

```bash
PROJECT_NUMBER=$(gcloud projects describe "$PROJECT_ID" --format="value(projectNumber)")

gcloud projects add-iam-policy-binding "$PROJECT_ID" \
    --member="serviceAccount:${PROJECT_NUMBER}-compute@developer.gserviceaccount.com" \
    --role="roles/editor" \
    --condition=None
```

W repozytorium to samo robi skrypt `./02_grant_permissions.sh`. Sam odczytuje projekt z konfiguracji gcloud i znajduje jego numer.

Nowe uprawnienia zaczynają działać po 1–2 minutach.

> **Dlaczego `roles/editor`?** To szeroka rola. Na szkoleniu jest wygodna, bo na pewno wystarczy. W prawdziwym projekcie nadaj węższą rolę **Cloud Run Builder** (`roles/run.builder`), którą do tego celu zaleca [dokumentacja Google](https://cloud.google.com/run/docs/configuring/services/build-service-account). To zasada najmniejszych uprawnień: każde konto dostaje tylko to, czego potrzebuje.

---

## Część B. Model i wdrożenie

### Krok 8. Pobierz kod i przygotuj środowisko Pythona

#### 8a. Pobierz repozytorium

```bash
git clone https://github.com/lechplace/fastapi-mnist.git
cd fastapi-mnist
```

Wszystkie dalsze polecenia wpisujesz w katalogu `fastapi-mnist`.

> Nie masz gita? Zainstaluj go w [kroku 3](#krok-3-zainstaluj-programy).

#### 8b. Sprawdź uv

**uv** instaluje właściwą wersję Pythona i biblioteki projektu w osobnym środowisku (katalog `.venv`). Dzięki temu nie zmienia niczego w Pythonie zainstalowanym w systemie.

uv instalujesz w [kroku 3](#krok-3-zainstaluj-programy). Sprawdź, czy działa: `uv --version`.

#### 8c. Zainstaluj biblioteki

```bash
uv sync
```

uv pobierze Pythona 3.11 i biblioteki projektu: TensorFlow, Keras, FastAPI, a do notebooków także Jupyter, matplotlib, Pillow i requests. Za pierwszym razem trwa to kilka minut.

Sprawdź:

```bash
uv run python -c "import keras; print(keras.__version__)"
```

Zobaczysz `3.14.1`.

> **Zawsze uruchamiaj programy przez `uv run`**, na przykład `uv run jupyter lab` albo `uv run uvicorn ...`. Wtedy masz pewność, że używasz bibliotek projektu, a nie innego Pythona z systemu.

### Krok 9. Wytrenuj model (notebook 01)

> Repozytorium zawiera gotowy model `mnist_model.keras`. Możesz pominąć ten krok i przejść do wdrożenia. Warto jednak zobaczyć, skąd model się bierze.

Uruchom Jupyter Lab:

```bash
uv run jupyter lab
```

1. W przeglądarce otworzy się Jupyter Lab.
2. Otwórz plik `notebooks/01_trening_modelu.ipynb`.
3. Wybierz z menu **Run → Run All Cells**.

Notebook:

- pobierze zbiór MNIST (około 11 MB),
- wytrenuje model w około minutę — dokładność na zbiorze testowym wyniesie około **96%**,
- zapisze model do pliku `mnist_model.keras` w głównym katalogu repozytorium (nadpisze model z repozytorium),
- sprawdzi, czy wersja Keras zgadza się z tą, którą Docker zainstaluje w kontenerze.

> **Dlaczego na swoim komputerze, a nie w Google Colab?** Model zapisany jedną wersją Keras może się nie wczytać w innej. uv instaluje dokładnie te wersje, które trafią do kontenera (plik `requirements.txt`). Colab ma własne, zwykle nowsze wersje — usługa w chmurze mogłaby wtedy nie wystartować. Dlatego notebook 04, zanim zacznie trening w Colabie, instaluje tam wersję Keras z `requirements.txt`.

Wolisz VS Code? Otwórz notebook w VS Code i wybierz kernel z katalogu `.venv` (**Select Kernel → Python Environments → .venv**).

### Krok 10. Sprawdź usługę na swoim komputerze (opcjonalnie)

Zanim wyślesz kod do chmury, sprawdź, czy działa u Ciebie. Błąd znaleziony teraz kosztuje kilka sekund, a nie kilka minut budowania w chmurze.

Uruchom usługę:

```bash
uv run uvicorn app:app --host 0.0.0.0 --port 8080
```

Po chwili zobaczysz `Application startup complete`. Teraz możesz:

- otworzyć [http://localhost:8080/docs](http://localhost:8080/docs) — interaktywną dokumentację API (Swagger UI),
- w drugim oknie terminala wpisać `curl http://localhost:8080/health` — odpowiedź to `{"status":"healthy"}`,
- w notebooku 02 wpisać `URL = "http://localhost:8080"` i uruchomić go.

Serwer zatrzymasz klawiszami **Ctrl+C**.

Masz Dockera? Sprawdź też kontener — ten sam, który zbuduje Cloud Build:

```bash
docker build -t mnist-api .
docker run -p 8080:8080 mnist-api
```

### Krok 11. Wdróż usługę na Cloud Run

```bash
./03_deploy.sh
```

Skrypt wywołuje jedno polecenie:

```bash
gcloud run deploy mnist-api \
    --source . \
    --region europe-west1 \
    --allow-unauthenticated \
    --memory 1Gi \
    --cpu 1 \
    --min-instances 0 \
    --max-instances 10 \
    --timeout 60
```

#### Co się dzieje po kolei

1. gcloud pakuje katalog projektu i wysyła go do Google Cloud. Pomija pliki wymienione w `.gitignore`, na przykład `.venv`.
2. Cloud Build buduje obraz kontenera według przepisu z `Dockerfile`.
3. Obraz trafia do Artifact Registry, do repozytorium `cloud-run-source-deploy`.
4. Cloud Run uruchamia kontener i nadaje mu publiczny adres HTTPS.

Przy pierwszym wdrożeniu gcloud zapyta o utworzenie repozytorium w Artifact Registry:

```text
Deploying from source requires an Artifact Registry Docker repository to store built containers.
A repository named [cloud-run-source-deploy] in region [europe-west1] will be created.

Do you want to continue (Y/n)?
```

Wpisz `Y` i naciśnij Enter.

Pierwsze wdrożenie trwa kilka minut — najdłużej instalacja TensorFlow w obrazie. Na końcu zobaczysz mniej więcej:

```text
Service [mnist-api] revision [mnist-api-00001-xyz] has been deployed and is serving 100 percent of traffic.
Service URL: https://mnist-api-123456789012.europe-west1.run.app
```

Adres z wiersza `Service URL` to adres Twojej usługi.

#### Co oznaczają opcje


| Opcja                     | Znaczenie                                                                                                                         |
| --------------------------- | ----------------------------------------------------------------------------------------------------------------------------------- |
| `--source .`              | zbuduj obraz z kodu w bieżącym katalogu — Docker na komputerze nie jest potrzebny                                              |
| `--region europe-west1`   | centrum danych w Belgii                                                                                                           |
| `--allow-unauthenticated` | usługa jest publiczna — odpyta ją każdy, kto zna adres                                                                        |
| `--memory 1Gi`, `--cpu 1` | pamięć i procesor dla jednej kopii usługi; TensorFlow potrzebuje sporo pamięci                                                |
| `--min-instances 0`       | bez ruchu Cloud Run wyłącza usługę i nie płacisz za jej pracę; za to pierwsze zapytanie czeka na uruchomienie (zimny start) |
| `--max-instances 10`      | najwyżej 10 kopii naraz — górna granica kosztów przy dużym ruchu                                                             |
| `--timeout 60`            | zapytanie trwające dłużej niż 60 sekund zostanie przerwane                                                                    |

Usługę zobaczysz też w konsoli: [https://console.cloud.google.com/run](https://console.cloud.google.com/run). Znajdziesz tam logi, metryki i listę wersji.

Logi możesz też przeczytać w terminalu:

```bash
gcloud run services logs read mnist-api --region europe-west1
```

### Krok 12. Odpytaj usługę (notebook 02)

#### 12a. Szybki test z terminala

```bash
URL=$(gcloud run services describe mnist-api --region europe-west1 --format="value(status.url)")
curl "$URL/health"
```

Odpowiedź to `{"status":"healthy"}`. Pierwsze zapytanie może trwać 10–30 sekund — to zimny start. Kolejne są szybkie.

#### 12b. Skrypt testowy

```bash
./04_test_request.sh
```

Skrypt sam znajdzie adres usługi, pobierze cyfrę ze zbioru testowego MNIST i wyśle ją do `/predict`. Wypisze cyfrę, którą rozpoznał model, i jego pewność.

#### 12c. Notebook 02

```bash
uv run jupyter lab
```

Otwórz plik `notebooks/02_odpytanie_uslugi.ipynb` i uruchamiaj komórki po kolei. Notebook:

- sam odczyta adres usługi przez gcloud — albo wklej adres do zmiennej `URL`,
- wyśle cyfrę ze zbioru MNIST i pokaże wykres prawdopodobieństw,
- wyśle obraz z pliku `przykladowa_cyfra.png` — możesz podmienić go na własny rysunek,
- pokaże, jak usługa reaguje na błędne zapytanie.

Ten notebook **nie używa TensorFlow**. Klient potrzebuje tylko HTTP i JSON — model działa w chmurze. Dlatego notebook 02 zadziała też w Google Colab: otwórz go przyciskiem *Open in Colab* na jego początku i wklej adres usługi do zmiennej `URL`. Plik `przykladowa_cyfra.png` notebook pobierze sam.

> **Szybka wersja:** notebook `notebooks/03_szybki_test.ipynb` ma kilka komórek. Sprawdza `/health`, wysyła 8 cyfr z MNIST i pokazuje je z odpowiedzią modelu. Adres usługi wpisujesz w nim na stałe w zmiennej `URL`, więc nie potrzebuje gcloud.

#### 12d. Przeglądarka

Otwórz adres usługi z dopiskiem `/docs`, na przykład `https://mnist-api-123456789012.europe-west1.run.app/docs`. Zobaczysz opis API i wyślesz zapytanie z formularza.

### Krok 13. Wdróż nową wersję modelu

1. Zmień model — na przykład w notebooku 01 ustaw `epochs=5` i uruchom go ponownie.
2. Wdróż jeszcze raz:

   ```bash
   ./03_deploy.sh
   ```

Cloud Run utworzy nową wersję usługi (*rewizję*) i przełączy na nią ruch bez przerwy w działaniu. Adres usługi się nie zmienia.

Listę wersji pokaże polecenie:

```bash
gcloud run revisions list --service mnist-api --region europe-west1
```

### Krok 14. Posprzątaj

Usługa z `--min-instances 0` nic nie kosztuje, gdy nikt jej nie używa. Pamiętaj jednak, że:

- usługa jest publiczna — każdy, kto zna adres, może ją odpytać,
- obraz kontenera zajmuje miejsce w Artifact Registry, a przechowywanie ponad darmowy limit jest płatne.

#### Opcja A. Usuń cały projekt (zalecane po szkoleniu)

```bash
gcloud projects delete "$PROJECT_ID"
```

To zatrzymuje wszystkie zasoby i opłaty w projekcie. Przez 30 dni możesz go jeszcze przywrócić poleceniem `gcloud projects undelete "$PROJECT_ID"`.

#### Opcja B. Zostaw projekt, usuń zasoby

```bash
# usługa Cloud Run
gcloud run services delete mnist-api --region europe-west1

# obrazy kontenerów w Artifact Registry
gcloud artifacts repositories delete cloud-run-source-deploy --location europe-west1

# kod źródłowy wysłany do budowania: wypisz zasobniki (buckets)...
gcloud storage ls
# ...i usuń te utworzone przy wdrożeniu (z "cloudbuild" albo "run-sources" w nazwie)
gcloud storage rm --recursive gs://NAZWA_ZASOBNIKA
```

---

## Dodatki

### Ile to kosztuje

- **W okresie próbnym: 0 zł.** Koszty pokrywa kredyt 300 USD.
- **Cloud Run** ma miesięczny darmowy limit, między innymi 2 mln zapytań. Przy `--min-instances 0` usługa bez ruchu nie zużywa procesora.
- **Cloud Build** ma darmowy miesięczny limit minut budowania. Jedno wdrożenie to kilka minut.
- **Artifact Registry** pobiera opłatę za przechowywanie obrazów ponad darmowy limit. Obraz z TensorFlow jest duży (setki MB), więc warto po szkoleniu posprzątać ([krok 14](#krok-14-posprzątaj)).

Aktualny cennik: [https://cloud.google.com/run/pricing](https://cloud.google.com/run/pricing). Warunki okresu próbnego: [https://cloud.google.com/free](https://cloud.google.com/free).

### Gdy coś nie działa

#### `gcloud: command not found` zaraz po instalacji

Terminal nie widzi jeszcze nowego programu. Zamknij terminal i otwórz go ponownie.

#### `./03_deploy.sh: Permission denied`

Plik nie ma prawa do uruchamiania. Wpisz `chmod +x *.sh` albo uruchom skrypt przez `bash 03_deploy.sh`.

#### `Billing account for project ... is not found` albo `billing must be enabled`

Projekt nie ma podpiętego konta rozliczeniowego. Wróć do [kroku 5d](#5d-podepnij-konto-rozliczeniowe).

#### `PERMISSION_DENIED` albo błąd 403 podczas budowania (np. `does not have storage.objects.get access`)

Konto serwisowe Cloud Build nie ma uprawnień. Wykonaj [krok 7](#krok-7-nadaj-uprawnienia), odczekaj 2 minuty i uruchom `./03_deploy.sh` ponownie.

#### W kroku 7: `Service account ...-compute@developer.gserviceaccount.com does not exist`

Domyślne konto serwisowe jeszcze nie powstało. Włącz Compute Engine, odczekaj minutę i powtórz krok 7:

```bash
gcloud services enable compute.googleapis.com
```

#### Błąd przy `--allow-unauthenticated`, np. `One or more users named in the policy do not belong to a permitted customer`

Używasz konta firmowego, w którym administrator zablokował publiczne usługi. Usługa odpowiada wtedy błędem `403 Forbidden`. Użyj prywatnego konta Google albo poproś administratora o zgodę.

#### `The user-provided container failed to start and listen on the port defined by the PORT=8080`

Kontener nie wystartował. Przeczytaj logi:

```bash
gcloud run services logs read mnist-api --region europe-west1
```

Najczęstsze przyczyny widoczne w logach:

- `Memory limit of 1024 MiB exceeded` — za mało pamięci. W pliku `03_deploy.sh` zmień `--memory 1Gi` na `--memory 2Gi`.
- `Unrecognized keyword arguments passed to Dense` — model zapisano inną wersją Keras niż ta w kontenerze. Wytrenuj model przez `uv run jupyter lab` ([krok 9](#krok-9-wytrenuj-model-notebook-01)) albo przywróć model z repozytorium: `git checkout mnist_model.keras`.

#### `No module named 'keras'` (albo `requests`, `matplotlib`) w notebooku

Jupyter używa innego Pythona niż środowisko projektu. Uruchamiaj go przez `uv run jupyter lab`. Jeśli to nie pomaga — bo masz wcześniej zainstalowany globalny kernel `python3` — zarejestruj kernel projektu:

```bash
uv run python -m ipykernel install --user --name fastapi-mnist --display-name "Python (fastapi-mnist)"
```

Potem w Jupyterze wybierz **Kernel → Change Kernel… → Python (fastapi-mnist)**.

#### Pierwsze zapytanie trwa kilkanaście sekund

To zimny start: przy `--min-instances 0` Cloud Run uruchamia kontener dopiero przy pierwszym zapytaniu. Jeśli to przeszkadza, ustaw `--min-instances 1` — ale wtedy płacisz za stale działającą kopię usługi.

#### `400` z komunikatem `Oczekiwano shape (28, 28)`

Wysłany obraz ma zły rozmiar. Usługa przyjmuje dokładnie 28×28 liczb z zakresu 0–1. Zobacz, jak przygotować obraz, w notebooku 02, w kroku 5.

#### Notebook 02: `gcloud nie zwrócił adresu usługi`

gcloud pracuje na innym projekcie albo usługa jeszcze nie istnieje. Sprawdź projekt poleceniem `gcloud config list` albo wklej adres usługi ręcznie do zmiennej `URL`.

### Ściąga poleceń

```bash
# Część A — robisz raz
gcloud auth login
export PROJECT_ID="mnist-twoje-imie-2026"
gcloud projects create "$PROJECT_ID"
gcloud billing accounts list
gcloud billing projects link "$PROJECT_ID" --billing-account=XXXXXX-XXXXXX-XXXXXX

git clone https://github.com/lechplace/fastapi-mnist.git && cd fastapi-mnist
./00_set_project.sh "$PROJECT_ID"
./01_enable_apis.sh
./02_grant_permissions.sh

# Część B
uv sync
uv run jupyter lab          # notebooks/01 — trening, notebooks/02 — odpytanie
./03_deploy.sh
./04_test_request.sh

# Sprzątanie
gcloud projects delete "$PROJECT_ID"
```

---

### Dokumentacja techniczna

#### API


| Metoda | Ścieżka  | Opis                                                        |
| -------- | ------------ | ------------------------------------------------------------- |
| GET    | `/`        | Status i metadane modelu.                                   |
| GET    | `/health`  | Health check dla load balancerów i Kubernetes.             |
| POST   | `/predict` | Predykcja cyfry dla obrazu 28×28 liczb z zakresu `[0, 1]`. |
| GET    | `/docs`    | Interaktywna dokumentacja (Swagger UI).                     |

**`POST /predict` — zapytanie:**

```json
{ "image": [[0.0, 0.1, ...], ...] }
```

`image` to macierz `28×28` liczb znormalizowanych do `[0, 1]`. Inny kształt zwraca błąd `400`.

**Odpowiedź:**

```json
{
  "predicted_class": 7,
  "probabilities": [0.001, 0.002, ..., 0.95]
}
```

Model wczytuje się **raz**, przy starcie aplikacji — nie przy każdym zapytaniu.

#### Zależności

Zależności zarządza uv (`pyproject.toml` + `uv.lock`):

- grupa główna — biblioteki usługi: FastAPI, Keras, TensorFlow, NumPy, uvicorn,
- grupa `dev` — biblioteki do notebooków: Jupyter Lab, matplotlib, Pillow, requests. Nie trafiają do obrazu Dockera.

`Dockerfile` instaluje biblioteki z pliku `requirements.txt`, który jest **generowany** z `uv.lock`. Po każdej zmianie zależności (`uv add ...`) wygeneruj go ponownie:

```bash
./regenerate_requirements.sh
# uv export --no-hashes --no-emit-project --no-dev -o requirements.txt
```

> ⚠️ Keras używa backendu TensorFlow. Wersja Keras, która **zapisała** model, nie może być nowsza od tej, która go **wczytuje** w kontenerze — inaczej `load_model` zgłosi błąd. Trzymaj się wersji z `uv.lock`.

#### Struktura projektu

```text
app.py                        # usługa FastAPI
mnist_model.keras             # wytrenowany model
Dockerfile                    # przepis na obraz kontenera
requirements.txt              # zależności dla Dockera (generowane z uv.lock)
pyproject.toml / uv.lock      # zależności projektu (uv)

notebooks/
  01_trening_modelu.ipynb     # trening i zapis modelu
  02_odpytanie_uslugi.ipynb   # odpytanie usługi przykładowym obrazem
  03_szybki_test.ipynb        # krótki test usługi: /health i 8 cyfr z MNIST
  04_calosc_w_colab.ipynb     # całe ćwiczenie w Google Colab, od logowania do sprzątania
  przykladowa_cyfra.png       # przykładowy obraz cyfry do notebooka 02

00_set_project.sh             # wybór projektu GCP (argument: PROJECT_ID)
01_enable_apis.sh             # włączenie usług Cloud Run, Cloud Build, Artifact Registry
02_grant_permissions.sh       # uprawnienia dla konta serwisowego Cloud Build
03_deploy.sh                  # wdrożenie na Cloud Run
04_test_request.sh            # test wdrożonej usługi
regenerate_requirements.sh    # generowanie requirements.txt z uv.lock
```
