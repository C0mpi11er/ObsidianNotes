# 🗜️ TAR — Quick Reference
> 🏛️ [[🏛️ HOME]]  ·  [[🗂️ QREF_HUB]]

> [!TLDR]
> **Compress → `czvf` · Extract → `xzvf`** (c=create, x=extract, z=gzip, v=verbose, f=file)

## Compress
```bash
tar -czvf archive_name.tar.gz directory_name      # gzip
tar -cjvf archive_name.tar.bz2 directory_name     # bzip2 (smaller, slower)
```

## Extract
```bash
tar -xzvf archive_name.tar.gz                      # gzip
tar -xzvf archive_name.tar.gz -C /target/dir       # extract to a specific dir
tar -tzvf archive_name.tar.gz                      # list contents WITHOUT extracting
```

> [!TIP]
> Mnemonic: **"e**X**tract **Z**ee **V**ault **F**ile" = `xzvf`. Drop `z` for a plain `.tar`.

---
> [!INFO] 🗂️ Navigation
> Section hub → [[🗂️ QREF_HUB]]  ·  Manual home → [[README]]

