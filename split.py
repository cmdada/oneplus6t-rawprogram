#!/usr/bin/env python3
# Run this from your firmware extract directory:
#   python3 split_settings.py
# It will produce rawprogram0.xml ... rawprogram5.xml and patch0.xml ... patch5.xml

import xml.etree.ElementTree as ET

tree = ET.parse('settings.xml')
root = tree.getroot()

for i in range(6):
    prog_el = root.find(f'Program{i}')
    patch_el = root.find(f'Patch{i}')

    if prog_el is not None:
        out = '<?xml version="1.0" encoding="utf-8" ?>\n<data>\n'
        for child in prog_el:
            attribs = ' '.join(f'{k}="{v}"' for k, v in child.attrib.items())
            out += f'  <{child.tag} {attribs}/>\n'
        out += '</data>\n'
        fname = f'rawprogram{i}.xml'
        with open(fname, 'w') as f:
            f.write(out)
        print(f'wrote {fname} ({len(prog_el)} entries)')

    if patch_el is not None:
        out = '<?xml version="1.0" encoding="utf-8" ?>\n<patches>\n'
        for child in patch_el:
            attribs = ' '.join(f'{k}="{v}"' for k, v in child.attrib.items())
            out += f'  <{child.tag} {attribs}/>\n'
        out += '</patches>\n'
        fname = f'patch{i}.xml'
        with open(fname, 'w') as f:
            f.write(out)
        print(f'wrote {fname} ({len(patch_el)} entries)')

print('\nDone. Now run:')
print('edl-ng --loader prog_firehose_ddr.elf --memory UFS rawprogram rawprogram*.xml patch*.xml')
