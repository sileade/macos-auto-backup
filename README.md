# macOS Auto Backup

A simple yet powerful solution to automatically back up your important folders to an external disk on macOS. Just plug in your drive, and the backup runs automatically.

This repository provides two backup strategies:

1.  **Full Backup**: Creates a new, timestamped folder for each backup. Ideal for keeping a version history of your files.
2.  **Incremental Backup**: Maintains a single, mirrored copy of your folders. Faster and saves space by only copying new or changed files.

[Русская версия (Russian Version)](docs/README_RU.md)

---

## Features

- **Fully Automatic**: Backs up when you connect your external drive.
- **Two Strategies**: Choose between full, versioned backups or fast, incremental syncs.
- **Easy Install**: A simple interactive script handles the setup.
- **macOS Notifications**: Get notified when backups start and finish.
- **Configurable**: Easily change the disk name, backup folders, and more.
- **Safe**: Uses `rsync` for reliable file transfers.
- **Clean**: Includes an uninstaller to remove all components cleanly.

## Quick Install

1.  **Clone or Download**
    - Clone the repository: `git clone https://github.com/YOUR_USERNAME/macos-auto-backup.git`
    - Or download the [latest release ZIP](https://github.com/YOUR_USERNAME/macos-auto-backup/archive/refs/heads/main.zip).

2.  **Run the Installer**
    - Open Terminal, navigate to the project folder, and run the installer:
    ```sh
    cd macos-auto-backup
    chmod +x install.sh
    ./install.sh
    ```

3.  **Follow the Prompts**
    - The script will ask you to choose a backup type (Full or Incremental) and enter the name of your external disk.

4.  **Grant Full Disk Access**
    - This is the most important step. For the script to access your Documents and Downloads folders, you must grant Full Disk Access to Terminal.
    - Go to **System Settings → Privacy & Security → Full Disk Access**.
    - Click **+**, find **Terminal** in `/Applications/Utilities/`, and add it.
    - If you use another terminal app like iTerm2, add that as well.

    ![Full Disk Access](docs/full_disk_access.png) *(Image to be added)*

## How It Works

The system uses two main components:

1.  **Bash Script (`backup.sh`)**: A powerful `rsync`-based script that handles the logic of copying files, managing folders, and sending notifications.
2.  **Launch Agent (`.plist` file)**: A small configuration file that tells macOS to `Watch` for your disk to be connected. When it sees the disk, it automatically runs the backup script.

## Manual Setup

If you prefer not to use the installer, you can set up the system manually.

1.  **Choose a Script**: Decide whether you want `full-backup` or `incremental-backup` and open the corresponding `backup.sh` file from the `scripts/` directory.

2.  **Configure the Script**: Edit the configuration variables at the top of the script, especially `EXTERNAL_DISK_NAME`.

3.  **Place the Script**: Copy the configured script to a permanent location, like `~/Scripts/backup_to_mydisk.sh`, and make it executable (`chmod +x ~/Scripts/backup_to_mydisk.sh`).

4.  **Configure the Launch Agent**: 
    - Copy the template from `launchd/com.autobackup.DISKNAME.plist`.
    - Rename it to something unique (e.g., `com.autobackup.mydisk.plist`).
    - Edit the file to replace `YOUR_USERNAME`, `YOUR_DISK_NAME`, and the script path with your actual values.

5.  **Install the Launch Agent**: 
    - Copy the configured `.plist` file to `~/Library/LaunchAgents/`.
    - Load it into the system:
    ```sh
    launchctl load ~/Library/LaunchAgents/com.autobackup.mydisk.plist
    ```

## Uninstall

To remove the backup system from your Mac, run the uninstaller script:

```sh
./uninstall.sh
```

The script will find and remove all related scripts, launch agents, and logs.

## License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

<!-- audit-2026-12-16:start -->
## 🔎 Состояние репозитория (аудит 16.12.2026)

| Параметр | Значение |
|---|---|
| Статус | Рабочая утилита (публичная): автоматическое резервное копирование «Документов» и «Загрузок» на внешний диск в macOS при подключении (launchd), полный и инкрементальный режимы |
| Стек | Shell (4) |
| Объём | 9 файлов, ~590 строк кода |
| CI | GitHub Actions не настроены. |

### Известные проблемы и рекомендации

- ShellCheck: `ls | grep` в `install.sh`/`uninstall.sh` (SC2010) ломается на именах с пробелами и спецсимволами — лучше glob или `find`; `local var=$(...)` маскирует код возврата (SC2155) в `scripts/full-backup/backup.sh`.
- На GitHub нет тегов (topics).

<!-- audit-2026-12-16:end -->
