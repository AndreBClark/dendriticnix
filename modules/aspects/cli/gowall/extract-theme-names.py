#!/usr/bin/env python3
import sys
import yaml

def main(config_path):
    with open(config_path) as f:
        data = yaml.safe_load(f)
    names = [t['name'] for t in data.get('themes', [])]
    print(' '.join(names))

if __name__ == '__main__':
    main(sys.argv[1])
