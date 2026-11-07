"""Validate bundletool delivery APKs and 16 KB ARM64 ELF/ZIP alignment."""
import argparse, io, json, struct, zipfile
from pathlib import Path
p=argparse.ArgumentParser(); p.add_argument('apks'); p.add_argument('--report'); a=p.parse_args()
report={'delivery_apks':0,'install_time_asset_packs':[],'arm64':[]}
with zipfile.ZipFile(a.apks) as delivery:
 for name in delivery.namelist():
  if not name.endswith('.apk'): continue
  report['delivery_apks']+=1
  if 'assetPackInstallTime' in name: report['install_time_asset_packs'].append(name)
  raw=delivery.read(name)
  with zipfile.ZipFile(io.BytesIO(raw)) as apk:
   for info in apk.infolist():
    if '/arm64-v8a/' not in info.filename or not info.filename.endswith('.so'): continue
    data=apk.read(info)
    assert data[:5]==b'\x7fELF\x02', info.filename
    offset=struct.unpack_from('<Q',data,32)[0]; size,num=struct.unpack_from('<HH',data,54)
    loads=[struct.unpack_from('<IIQQQQQQ',data,offset+i*size) for i in range(num) if struct.unpack_from('<I',data,offset+i*size)[0]==1]
    assert loads and all(v[7]>=16384 and (v[2]-v[3])%16384==0 for v in loads), name+': ELF alignment'
    local=info.header_offset
    namelen,extralen=struct.unpack_from('<HH',raw,local+26)
    dataoffset=local+30+namelen+extralen
    stored=info.compress_type==zipfile.ZIP_STORED
    if stored: assert dataoffset%16384==0, name+': ZIP alignment'
    report['arm64'].append({'apk':name,'library':info.filename,'elf_16kb':True,'uncompressed':stored,'zip_data_offset':dataoffset,'zip_16kb':dataoffset%16384==0 if stored else None})
assert report['delivery_apks'] and report['install_time_asset_packs'] and report['arm64'], 'Incomplete delivery'
if a.report: Path(a.report).write_text(json.dumps(report,indent=2),encoding='utf-8')
print(json.dumps(report,indent=2))
