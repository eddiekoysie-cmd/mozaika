# Мозайка / Mozaika

**Задачи, Бележки, Календар, Майндмап и Тефтерче в една програма, която стои на твоя компютър или сървър.** Данните ти са само при теб: няма акаунт, няма облак, няма реклами.

**[Виж страницата с видеата / See the page with videos](https://eddiekoysie-cmd.github.io/mozaika/)**

*[English below](#english)*

## Инсталиране
**Windows:** отвори PowerShell (Start → напиши `powershell`) и постави:
```powershell
irm https://raw.githubusercontent.com/eddiekoysie-cmd/mozaika/main/install.ps1 | iex
```
**Mac и Linux:** отвори Terminal и постави:
```sh
curl -fsSL --retry 3 https://raw.githubusercontent.com/eddiekoysie-cmd/mozaika/main/install.sh | sh
```
Ще те попита за език и къде да работи:
- **На тази машина:** отваря се само от нея, на http://localhost:8400, и тръгва сама при включване.
- **На мой сървър с Linux:** свързва се през SSH и я инсталира там.

При първото отваряне избираш парола. Не са нужни администраторски права, заема около 250 MB. Windows 10/11, macOS 13 или по-нова, Linux (x86 и ARM).

## На телефона
1. Инсталирай [Tailscale](https://tailscale.com/download) на машината с Мозайка и на телефона и влез с един и същ акаунт.
2. На машината отвори Настройки → Телефон и икони. Там са адресът и QR кодът.
3. Отвори адреса на телефона и го добави към началния екран.

4. За напомняния на заключения екран: Настройки → Известия. Сроковете може да се виждат и в календара на телефона: Настройки → Задачите в календара на телефона.

Телефонът се свързва само докато машината е будна; ако тя спи, напомнянията идват при събуждането ѝ.

## Команди
| | |
|---|---|
| Windows | `& "$env:LOCALAPPDATA\Mozaika\mozaika.cmd" help` |
| Mac | `~/Library/Application\ Support/Mozaika/mozaika help` |
| Linux | `~/.local/share/mozaika/mozaika help` |

`open`, `status`, `restart`, `password` (забравена парола), `backup файл.zip`, `phone`, `uninstall` (данните остават, освен ако не кажеш друго).

## Помощ
В програмата: бутонът „?“ горе вдясно или Настройки → Помощ. Има кратки видеа за всеки раздел и работи без интернет.

## Обновления и архив
- **Обновления:** Настройки → Обновления. Мозайка сама казва, когато има нова версия. Всяка е подписана, а преди обновяване се прави и проверява копие на данните. Ако новата не тръгне, старата се връща сама заедно с тях.
- **Архив:** Настройки → Архив. Всяка нощ се прави копие на същата машина. Оттам може да включиш и второ, в OneDrive, Google Drive, Dropbox, iCloud Drive или друга папка, а един файл си сваляш, когато решиш.

## Проблем или идея?
[Пиши тук](https://github.com/eddiekoysie-cmd/mozaika/issues/new?template=report.yml) или от Настройки → „Съобщи за проблем или идея“. Докладите са публични, затова не слагай лични данни.

---

## English
**Tasks, Notes, Calendar, Mind map and a money Ledger in one program that lives on your own computer or server.** Your data stays with you: no account, no cloud, no ads.

**Windows:** open PowerShell and paste
```powershell
irm https://raw.githubusercontent.com/eddiekoysie-cmd/mozaika/main/install.ps1 | iex
```
**Mac and Linux:** open Terminal and paste
```sh
curl -fsSL --retry 3 https://raw.githubusercontent.com/eddiekoysie-cmd/mozaika/main/install.sh | sh
```
It asks for a language and where to run: **on this machine** (http://localhost:8400, starts by itself) or **on your own Linux server** over SSH. You choose a password when you first open it. No administrator rights needed, about 250 MB. Windows 10/11, macOS 13 or newer, Linux (x86 and ARM).

**On the phone:** install [Tailscale](https://tailscale.com/download) on both devices, then open Settings → Phone and icons on the machine: the address and QR code are there. For reminders on the lock screen, turn on Settings → Notifications; Settings → Tasks in the phone’s calendar shows due dates in the phone’s calendar. The phone connects only while the machine is awake, and reminders wait until it is.

**Backup:** a copy is made every night on the same machine. In Settings → Backup you can add a second one in OneDrive, Google Drive, Dropbox, iCloud Drive or another folder, or download a single file at any time.

**Commands:** `open`, `status`, `restart`, `password`, `backup file.zip`, `phone`, `uninstall`; the table above shows where the program is on each system.

**Help:** the “?” button at the top right, or Settings → Help, with short videos for every section. It works without internet.

**Updates:** Settings → Updates. Mozaika tells you when there is a new version. Every version is signed, and your data is copied and the copy checked before an update. If a new version does not start, the old one comes back with your data. **Backup:** Settings → Backup; keep the file somewhere else, because nightly copies are on the same machine.

**Problem or idea?** [Write here](https://github.com/eddiekoysie-cmd/mozaika/issues/new?template=report.yml). Reports are public, so leave personal data out.

---
Free for personal use: [LICENSE](LICENSE). Third-party parts: [THIRD_PARTY.md](THIRD_PARTY.md).
