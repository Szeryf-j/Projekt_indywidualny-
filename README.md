# Aplikacja menedżerska
Aplikacja mobilna stworzona do zarządzania firmami np. warsztat, studio detailingu. Możliwe będzie zarządzanie klientami kiedy i co zostało zrobione oraz będzie robione, będzie ona dostępna dla każdego poziomu uprawień pracownika.
# Aplikacja warsztatowa Flutter

Prosty projekt desktopowy wykonany w **Flutterze** dla platformy **Windows**, przygotowany jako aplikacja do obsługi podstawowych informacji w warsztacie samochodowym.

## Funkcje aplikacji

Aplikacja umożliwia:

- logowanie użytkownika,
- zapisywanie sesji użytkownika,
- wylogowanie użytkownika,
- dodawanie i przechowywanie opisu pracownika,
- prowadzenie bazy klientów,
- zapisywanie danych samochodu klienta,
- dodawanie usług do kalendarza,
- wybór klienta z bazy podczas tworzenia wpisu,
- ustawianie daty wykonania usługi,
- ustawianie statusu usługi,
- dodawanie opisu usługi,
- wyświetlanie chronologicznej listy usług.

## Dane logowania

Użytkownik inicjalny zapisany w projekcie:

- **login:** `krystian`
- **hasło:** `test1`

## Struktura aplikacji

Aplikacja składa się z głównych ekranów:

- **Start** – ekran powitalny, opis pracownika, wylogowanie,
- **Kalendarz** – dodawanie wpisów usług dla klientów,
- **Klienci** – baza klientów i danych samochodów,
- **Usługi** – chronologiczna lista zapisanych usług.

## Technologie

Projekt został wykonany z użyciem:

- **Flutter 3.32.8**
- **Dart**
- **shared_preferences**

## Zapisywane dane

Dane są przechowywane lokalnie przy użyciu biblioteki `shared_preferences`.

Zapisywane są między innymi:

- stan zalogowania użytkownika,
- login użytkownika,
- opis pracownika,
- lista klientów,
- lista usług w kalendarzu.


## Wymagania

Aby uruchomić projekt, należy mieć:

- zainstalowany **Flutter 3.32.8**,
- skonfigurowane środowisko dla **Windows desktop**,
- Visual Studio z narzędziami do kompilacji aplikacji desktopowych.

## Opis projektu

Projekt przedstawia prostą aplikację warsztatową, której celem jest obsługa podstawowych danych dotyczących klientów, pojazdów i wykonywanych usług.  
Aplikacja ma charakter edukacyjny i została przygotowana jako projekt uczelniany w technologii Flutter.

## Diagram UML

Do projektu został przygotowany diagram klas UML przedstawiający zależności pomiędzy głównymi klasami systemu.

## Autor

Krystian Wesołowski

