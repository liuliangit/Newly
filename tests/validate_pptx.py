"""Check the package graph, not just ZIP/XML syntax. Pass a template or generated deck."""
import posixpath
import sys
import xml.etree.ElementTree as ET
import zipfile


def validate(path):
    with zipfile.ZipFile(path) as archive:
        assert archive.testzip() is None
        names = set(archive.namelist())
        for required in ('ppt/presentation.xml', 'ppt/slides/slide1.xml'):
            assert required in names, f'Missing {required}'
        for prefix in ('ppt/slideMasters/', 'ppt/slideLayouts/', 'ppt/theme/'):
            assert any(n.startswith(prefix) and n.endswith('.xml') for n in names), f'Missing {prefix}'
        for name in names:
            if name.endswith(('.xml', '.rels')):
                root = ET.fromstring(archive.read(name))
                if name.endswith('.rels'):
                    base = posixpath.dirname(posixpath.dirname(name))
                    for rel in root:
                        if rel.get('TargetMode') == 'External':
                            continue
                        target = rel.attrib['Target']
                        resolved = target.lstrip('/') if target.startswith('/') else posixpath.normpath(posixpath.join(base, target))
                        assert resolved in names, f'{name}: missing target {resolved}'
        presentation = ET.fromstring(archive.read('ppt/presentation.xml'))
        ns = {'p': 'http://schemas.openxmlformats.org/presentationml/2006/main'}
        assert presentation.find('p:sldMasterIdLst', ns) is not None
        assert presentation.find('p:sldSz', ns) is not None
    print('PASS complete PPTX:', path)


if __name__ == '__main__':
    for path in sys.argv[1:]:
        validate(path)
