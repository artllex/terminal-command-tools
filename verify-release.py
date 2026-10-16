#!/usr/bin/env python3
"""Verify exact package contents, committed bytes and all download checksums."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import tarfile
import zipfile


def main():
    root = Path(__file__).resolve().parent
    parser = argparse.ArgumentParser()
    parser.add_argument('directory', nargs='?', type=Path, default=root / 'dist')
    args = parser.parse_args()
    version = (root / 'VERSION').read_text().strip()
    manifest = json.loads((root / 'release-packages.json').read_text())
    sums = {}
    for line in (args.directory / 'SHA256SUMS.txt').read_text().splitlines():
        checksum, name = line.split('  ', 1)
        assert name not in sums, 'Duplicate checksum entry'
        sums[name] = checksum
    expected_assets = set()
    for package in manifest['packages']:
        prefix = f"terminal-command-tools-{package['id']}-{version}"
        name = prefix + '.' + package['format']
        expected_assets.add(name)
        path = args.directory / name
        assert hashlib.sha256(path.read_bytes()).hexdigest() == sums[name], 'Checksum mismatch: ' + name
        if package['format'] == 'zip':
            with zipfile.ZipFile(path) as archive:
                assert archive.testzip() is None, 'ZIP CRC error'
                members = [entry.filename for entry in archive.infolist() if not entry.is_dir()]
                contents = {entry: archive.read(entry) for entry in members}
        else:
            with tarfile.open(path, 'r:gz') as archive:
                assert all(entry.isfile() or entry.isdir() for entry in archive), 'Unexpected archive link/type'
                members = [entry.name for entry in archive if entry.isfile()]
                contents = {entry: archive.extractfile(entry).read() for entry in members}
        expected = {prefix + '/' + destination for destination in package['files'].values()}
        assert len(members) == len(set(members)), 'Duplicate archive paths'
        assert set(members) == expected, 'Unexpected/missing files in ' + name
        for source, destination in package['files'].items():
            committed = subprocess.run(['git', 'show', 'HEAD:' + source], cwd=root, check=True, capture_output=True).stdout
            assert contents[prefix + '/' + destination] == committed, 'Content differs from HEAD: ' + source
        print(f"PASS: {name}: {len(members)} files, committed bytes and SHA-256")
    assert set(sums) == expected_assets, 'Checksum list must contain exactly the three packages'
    print('PASS: one release, three platform packages; no unrelated files included.')


if __name__ == '__main__':
    main()
