# D1 Backup and Restore Utility

This utility preserves and restores the D1 preparation package on the `leif-adm` host.
It contains the same two Bash scripts tested in the D1 workflow:

- `scripts/backup_d1.sh` — creates a timestamped `tar.gz` backup and a SHA-256 checksum, then verifies the checksum.
- `scripts/restore_d1.sh` — verifies the checksum, checks archive member paths, and extracts into a new timestamped restore directory. It does not overwrite the original D1 directory.

## Environment used in the tested setup

| Setting | Path |
|---|---|
| D1 source | `/root/RCS/DataPrep/D1` |
| Backup destination | `/home/D1_Backups` |
| Restore destination root | `/home/D1_Restores` |

The paths are intentionally fixed to match the tested `leif-adm` setup. Review and change them before using these scripts on another host or directory layout.

## Install on `leif-adm`

Copy the scripts to `/root/RCS/DataPrep/`, then run:

```bash
chmod 700 /root/RCS/DataPrep/backup_d1.sh
chmod 700 /root/RCS/DataPrep/restore_d1.sh
```

## Take a backup

```bash
bash /root/RCS/DataPrep/backup_d1.sh
```

The script prints the exact archive and checksum paths. Keep the `.tar.gz` and matching `.tar.gz.sha256` file together.

## List backups

```bash
ls -lht /home/D1_Backups/
```

## Verify a backup checksum manually

```bash
cd /home/D1_Backups
sha256sum -c D1_<timestamp>.tar.gz.sha256
```

Replace the example filename with the actual backup filename.

## Restore a backup

```bash
bash /root/RCS/DataPrep/restore_d1.sh \
  /home/D1_Backups/D1_<timestamp>.tar.gz
```

The script creates a new directory such as:

```text
/home/D1_Restores/D1_RESTORED_<timestamp>/D1
```

It does not replace or modify `/root/RCS/DataPrep/D1`.

## Scope and limitations

- The current backup script backs up **only** `/root/RCS/DataPrep/D1`.
- It does not include experiment outputs, HPC telemetry, or datasets stored elsewhere (for example, under `/opt/5g-lab/datasets`).
- `/home` is a separate partition from `/`, but both are on the same physical disk in the tested host. This local copy does not protect against physical disk failure. Maintain an additional off-host copy for disaster recovery.
- A SHA-256 checksum detects accidental corruption or modification; by itself, it does not prove who created an archive or that the archive is trustworthy.
- Do not commit backup archives, checksums containing private data, credentials, or experimental data to a public GitHub repository. Keep the scripts and documentation in Git; store backup archives in an approved protected backup location.

## Validation performed in the tested workflow

The scripts were used to create a D1 archive, verify its SHA-256 checksum, restore it into a separate directory, and compare the restored files against the D1 release manifest. All 104 manifest-tracked files and the release-manifest checksum passed that restore validation.
