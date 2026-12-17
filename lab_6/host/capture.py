import argparse
import sys
import time
from pathlib import Path

import serial

N_BYTES = 1024
GAP = 0.2
NOISE_MAX = 16
FOLDER = Path(__file__).resolve().parent / "data"
DEADBEEF = bytes.fromhex("DEADBEEF") * (N_BYTES // 4)


def read_frame(port):
    """Ждёт первый байт сколько угодно, затем читает до паузы GAP."""
    first = b""
    while not first:
        first = port.read(1)
    buf = bytearray(first)
    port.timeout = GAP
    while True:
        chunk = port.read(max(1, port.in_waiting))
        if not chunk:
            break
        buf += chunk
    port.timeout = 1
    return bytes(buf)


def reopen(name):
    """Порт пропал (плата переподключилась): ждём, пока он появится снова."""
    print(f"Порт {name} пропал. Жду его возвращения...")
    while True:
        time.sleep(0.5)
        try:
            port = serial.Serial(name, 115200, timeout=1)
            port.reset_input_buffer()
            print(f"Порт {name} снова открыт.")
            return port
        except (serial.SerialException, OSError):
            pass


def next_path(prefix, ext):
    numbers = [int(f.stem.split("_")[1]) for f in FOLDER.glob(f"{prefix}_[0-9]*.{ext}")]
    return FOLDER / f"{prefix}_{max(numbers, default=0) + 1:03d}.{ext}"


def main():
    ap = argparse.ArgumentParser(description="Приём кадров PUF с Basys 3")
    ap.add_argument("port", help="например /dev/ttyUSB1 или /dev/serial/by-id/...-if01-port0")
    ap.add_argument("--runs", type=int, default=0, help="сколько кадров сохранить (0 = без ограничения)")
    args = ap.parse_args()

    FOLDER.mkdir(exist_ok=True)
    try:
        port = serial.Serial(args.port, 115200, timeout=1)
    except (serial.SerialException, OSError) as e:
        sys.exit(f"Не удалось открыть {args.port}: {e}\n"
                 "(нет прав: добавьте себя в группу dialout; порт занят; неверное имя порта)")

    saved = 0
    try:
        port.reset_input_buffer()
        print(f"Слушаю {args.port}, 115200 8N1. Запуск снимка - SW0 на плате. Выход - Ctrl+C.")
        try:
            while args.runs == 0 or saved < args.runs:
                try:
                    frame = read_frame(port)
                except (serial.SerialException, OSError):
                    port.close()
                    port = reopen(args.port)
                    continue
                stamp = time.strftime("%H:%M:%S")

                if len(frame) < NOISE_MAX:
                    print(f"[{stamp}] помеха: {len(frame)} байт, пропущено")
                elif len(frame) != N_BYTES:
                    path = next_path("bad", "bin")
                    path.write_bytes(frame)
                    print(f"[{stamp}] ОШИБКА: принято {len(frame)} из {N_BYTES} байт -> {path}")
                elif frame == DEADBEEF:
                    print(f"[{stamp}] тест DEADBEEF пройден (файл не создаётся)")
                else:
                    bits = "".join(str((byte >> k) & 1) for byte in frame for k in range(8))
                    path = next_path("puf", "txt")
                    with open(path, "x") as f:       # "x": существующий файл не перезаписывается
                        f.write(bits + "\n")
                    saved += 1
                    total = f"/{args.runs}" if args.runs else ""
                    print(f"[{stamp}] кадр {saved}{total}: сохранён {path}")
        except KeyboardInterrupt:
            print("\nОстановлено пользователем.")
    finally:
        port.close()
    print(f"Сохранено кадров: {saved} (папка {FOLDER})")


if __name__ == "__main__":
    main()
