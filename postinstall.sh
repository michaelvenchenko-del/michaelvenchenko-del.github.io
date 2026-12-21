#!/usr/bin/env bash
set -e

GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${CYAN}=====================================================${NC}"
echo -e "${CYAN}   ❄️  frozenOS NEXT — Мастер пост-установки         ${NC}"
echo -e "${CYAN}=====================================================${NC}"

if command -v rpm-ostree &>/dev/null; then
    OS_TYPE="silverblue"
    echo -e "Обнаружена редакция: ${GREEN}Fedora Silverblue (Atomic)${NC}"
elif command -v apt &>/dev/null; then
    OS_TYPE="ubuntu"
    echo -e "Обнаружена редакция: ${GREEN}Ubuntu 26.04 LTS${NC}"
else
    echo -e "${YELLOW}Неизвестная система. Будут использованы только универсальные Flatpak-пакеты.${NC}"
    OS_TYPE="unknown"
fi

echo ""
echo "1. Подключаем репозиторий приложений Flathub..."
flatpak remote-add --if-not-exists flathub https://flathub.org

install_flatpak() {
    echo -e "${CYAN}--> Установка $1...${NC}"
    flatpak install -y flathub "$2"
}

echo ""
echo "Выберите, что установить (введите номера через пробел, например: 1 2 4, или 'all' для всего):"
echo "  1) 🎮 Steam (Игровой клиент)"
echo "  2) 💬 Discord / Vesktop (Голосовой и текстовый чат)"
echo "  3) 🎥 OBS Studio (Запись экрана и стриминг)"
echo "  4) 🎬 VLC Media Player (Всеядный видеоплеер)"
echo "  5) 🎨 GIMP + Krita (Графические редакторы)"
echo "  6) 📦 Базовое обновление системы (apt / rpm-ostree)"
echo "  0) Выход"
echo ""
read -rp "Ваш выбор: " CHOICES

if [[ "$CHOICES" == "0" || -z "$CHOICES" ]]; then
    echo "Выход без изменений."
    exit 0
fi

if [[ "$CHOICES" == "all" ]]; then
    CHOICES="1 2 3 4 5 6"
fi

for item in $CHOICES; do
    case $item in
        1)
            install_flatpak "Steam" "com.valvesoftware.Steam"
            ;;
        2)
            install_flatpak "Vesktop (Discord с рабочим захватом звука в Wayland)" "dev.vencord.Vesktop"
            ;;
        3)
            install_flatpak "OBS Studio" "com.obsproject.Studio"
            ;;
        4)
            install_flatpak "VLC" "org.videolan.VLC"
            ;;
        5)
            install_flatpak "GIMP" "org.gimp.GIMP"
            install_flatpak "Krita" "org.kde.krita"
            ;;
        6)
            echo -e "${CYAN}--> Обновление базовой системы...${NC}"
            if [[ "$OS_TYPE" == "ubuntu" ]]; then
                sudo apt update && sudo apt upgrade -y && sudo apt autoremove -y
            elif [[ "$OS_TYPE" == "silverblue" ]]; then
                rpm-ostree upgrade
            fi
            ;;
        *)
            echo -e "${YELLOW}Пропущен неизвестный пункт: $item${NC}"
            ;;
    esac
done

echo ""
echo -e "${GREEN}✅ Готово! Установка завершена.${NC}"
if [[ "$OS_TYPE" == "silverblue" && "$CHOICES" == *"6"* ]]; then
    echo -e "${YELLOW}Примечание для Silverblue: для применения обновлений rpm-ostree перезагрузите ПК.${NC}"
fi
