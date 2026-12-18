from pathlib import Path
from datetime import datetime
import struct

FILES = [
    "boot_a.bin", "vendor_boot_a.bin", "init_boot_a.bin",
    "boot_b.bin", "vendor_boot_b.bin", "init_boot_b.bin"
]

def u32(data, offset):
    return struct.unpack_from("<I", data, offset)[0]

def u64(data, offset):
    return struct.unpack_from("<Q", data, offset)[0]

def align(n, page):
    return (n + page - 1) // page * page

def parse_vendor(path):
    with path.open("rb") as f:
        h = f.read(4096)

    if h[:8] != b"VNDRBOOT":
        raise ValueError(f"{path.name}: неверная сигнатура")

    version = u32(h, 8)
    page = u32(h, 12)
    ramdisk_size = u32(h, 24)
    header_size = u32(h, 2096)
    dtb_size = u32(h, 2100)
    dtb_addr = u64(h, 2104)

    table_size = u32(h, 2112)
    entries = u32(h, 2116)
    entry_size = u32(h, 2120)
    bootconfig = u32(h, 2124)

    table_offset = (
        align(header_size, page)
        + align(ramdisk_size, page)
        + align(dtb_size, page)
    )

    result = [
        f"Файл: {path.name}",
        f"Header version: {version}",
        f"Page size: {page}",
        f"Header size: {header_size}",
        f"Vendor ramdisk size: {ramdisk_size}",
        f"DTB size: {dtb_size}",
        f"DTB address: 0x{dtb_addr:X}",
        f"Table size: {table_size}",
        f"Table entries: {entries}",
        f"Table entry size: {entry_size}",
        f"Bootconfig size: {bootconfig}",
        f"Table offset: {table_offset}",
    ]

    if entries * entry_size != table_size:
        result.append("WARNING: table size не совпадает с количеством записей")
        return result

    if entry_size < 108:
        result.append("WARNING: размер записи меньше ожидаемого")
        return result

    with path.open("rb") as f:
        f.seek(table_offset)
        table = f.read(table_size)

    if len(table) != table_size:
        result.append("WARNING: таблица обрезана")
        return result

    for i in range(entries):
        e = table[i * entry_size:(i + 1) * entry_size]
        size = u32(e, 0)
        offset = u32(e, 4)
        kind = u32(e, 8)
        name = e[12:44].split(b"\0", 1)[0].decode(
            "ascii", errors="replace"
        )
        board_ids = [
            u32(e, 44 + j * 4)
            for j in range(16)
        ]

        result.extend([
            f"  Запись #{i}",
            f"  Ramdisk size: {size}",
            f"  Ramdisk offset: {offset}",
            f"  Type: {kind}",
            f"  Name: {name}",
            "  Board IDs: " + ", ".join(
                f"{x:08X}" for x in board_ids if x
            ),
        ])

    return result

def ramdisk_size(path):
    with path.open("rb") as f:
        h = f.read(64)

    if h[:8] != b"ANDROID!":
        raise ValueError(f"{path.name}: неверная сигнатура")

    return u32(h, 12)

def main():
    root = Path(__file__).resolve().parent

    candidates = [
        p for p in [root] + list(root.rglob("*"))
        if p.is_dir() and all((p / n).is_file() for n in FILES)
    ]

    if not candidates:
        print("Папка бэкапа не найдена.")
        return

    if len(candidates) == 1:
        source = candidates[0]
    else:
        for i, p in enumerate(candidates, 1):
            print(f"{i}. {p.name}")
        choice = input("Выбери номер бэкапа: ").strip()
        if not choice.isdigit() or not 1 <= int(choice) <= len(candidates):
            print("Неверный выбор.")
            return
        source = candidates[int(choice) - 1]

    report = [
        "TB710FU VENDOR_BOOT AUDIT",
        f"Дата: {datetime.now().astimezone().isoformat()}",
        ""
    ]

    for slot in ("a", "b"):
        report.append(f"========== SLOT {slot.upper()} ==========")
        report.extend(parse_vendor(source / f"vendor_boot_{slot}.bin"))

        boot_rd = ramdisk_size(source / f"boot_{slot}.bin")
        init_rd = ramdisk_size(source / f"init_boot_{slot}.bin")
        vendor_rd = u32(
            (source / f"vendor_boot_{slot}.bin").read_bytes()[:4096],
            24
        )

        total = boot_rd + init_rd + vendor_rd
        aligned = align(total, 4096)

        budget = (
            256 * 1024 * 1024
            - 524288
            - aligned
            - 8192
            - 2097152
        )

        report.extend([
            f"Boot ramdisk: {boot_rd}",
            f"Init boot ramdisk: {init_rd}",
            f"Total ramdisk: {total}",
            f"Aligned total: {aligned}",
            f"Расчётное окно по формуле проекта: {budget} bytes",
            ""
        ])

    output = root / "TB710FU_VENDOR_BOOT_REPORT.txt"
    output.write_text("\n".join(report), encoding="utf-8")
    print("\n".join(report))
    print("\nОтчёт сохранён:", output.name)

if __name__ == "__main__":
    main()