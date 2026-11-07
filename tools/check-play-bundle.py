"""Check native ELF alignment and accidental private/debug payloads in a release AAB."""
import argparse, pathlib, re, struct, zipfile, xml.etree.ElementTree as ET
p=argparse.ArgumentParser(); p.add_argument('bundle'); p.add_argument('--manifest'); a=p.parse_args()
count=0
with zipfile.ZipFile(a.bundle) as z:
    assert 'BundleConfig.pb' in z.namelist(), 'Not an Android app bundle'
    names=set(z.namelist())
    required=['assets/players/adult/athlete.glb.import','assets/players/adult/athlete-mobile.glb.import','assets/players/jersey-numbers.png.import','assets/audio/music/prematch.ogg.import','assets/ui/home/cinematic-home-v2.png.import']
    for resource in required:
        matches=[n for n in names if n.endswith('/assets/'+resource)]
        assert len(matches)==1, 'Missing/ambiguous imported game resource: '+resource
        entry=matches[0]
        prefix=entry[:-len(resource)]
        mapping=re.search(r'^path="res://([^"\r\n]+)"',z.read(entry).decode(),re.M)
        assert mapping and prefix+mapping.group(1) in names, 'Missing imported payload: '+resource
    assert any(n.endswith('/assets/assets/players/athlete_kit.shader') for n in names), 'Missing player kit shader'
    assert any(n.endswith('/assets/assets/legal/privacy-policy.txt') for n in names), 'Missing in-app privacy policy'
    assert not any('portraits-preview' in n.lower() or 'neymar' in n.lower() or 'lamine-yamal' in n.lower() for n in names), 'Celebrity preview asset in Play bundle'
    print('Required player/music/Home/privacy resources and celebrity exclusion PASS')
    for name in z.namelist():
        lower=name.lower()
        assert not lower.endswith(('.jks','.keystore','.password')), 'Private key in bundle'
        if '/assets/' in lower:
            relative=lower.split('/assets/',1)[1]
            assert not relative.startswith(('saves/','logs/','tests/','tools/','docs/')), 'Development payload: '+name
        if '/lib/arm64-v8a/' in name and name.endswith('.so'):
            data=z.read(name)
            assert data[:5]==b'\x7fELF\x02', 'Expected ELF64'
            offset=struct.unpack_from('<Q',data,32)[0]
            size,num=struct.unpack_from('<HH',data,54)
            loads=[struct.unpack_from('<IIQQQQQQ',data,offset+i*size) for i in range(num) if struct.unpack_from('<I',data,offset+i*size)[0]==1]
            assert loads and all(v[7]>=16384 and (v[2]-v[3])%16384==0 for v in loads), '16 KB alignment failed: '+name
            print(name+': 16 KB LOAD alignment PASS'); count+=1
    assert count>0, 'No ARM64 native library'
    assert any(n.startswith('META-INF/') and n.endswith('.RSA') for n in z.namelist()), 'Missing signing block (verify separately with jarsigner)'
print('Release bundle payload/native checks PASS')

if a.manifest:
    manifest=ET.parse(a.manifest).getroot()
    ns='{http://schemas.android.com/apk/res/android}'
    app=manifest.find('application')
    sdk=manifest.find('uses-sdk')
    assert manifest.get('package')=='com.agenticfootball.game', 'Unexpected package name'
    assert app is not None and app.get(ns+'debuggable','false') not in ('true','1'), 'Debuggable release'
    assert app.get(ns+'testOnly','false') not in ('true','1'), 'Test-only release'
    assert sdk is not None and int(sdk.get(ns+'targetSdkVersion','0'))>=36, 'Target SDK below API36'
    assert int(sdk.get(ns+'minSdkVersion','0'))>=24, 'Minimum SDK below API24: incompatible with enabled Google Play automatic protection'
    assert manifest.get(ns+'versionCode')=='51' and manifest.get(ns+'versionName')=='0.14.8', 'Wrong final bundle version'
    assert not manifest.findall('uses-permission'), 'Unexpected Android permission in offline release'
    print('Release manifest flags/package/API checks PASS')
