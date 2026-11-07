"""Install Godot 3.6.3's official prebuilt Android Gradle template on D:."""
import argparse, io, pathlib, zipfile
p=argparse.ArgumentParser()
p.add_argument('--templates',default='D:/Godot/AndroidTools/templates.tpz')
a=p.parse_args()
root=pathlib.Path(__file__).resolve().parent.parent
build=root/'android/build'
if (build/'build.gradle').exists():
    raise SystemExit('Android build already exists; refusing to overwrite local modifications.')
with zipfile.ZipFile(a.templates) as archive:
    version=archive.read('templates/version.txt').decode().strip()
    if version != '3.6.3.stable':
        raise SystemExit('Expected Godot 3.6.3.stable templates')
    with zipfile.ZipFile(io.BytesIO(archive.read('templates/android_source.zip'))) as template:
        for name in template.namelist():
            if not (build/name).resolve().is_relative_to(build.resolve()):
                raise SystemExit('Unsafe archive path')
        template.extractall(build)
(root/'android/.gdignore').write_text('')
(root/'android/.build_version').write_text(version)
p=build/'config.gradle'
p.write_text(p.read_text().replace("buildTools         : '36.1.0'", "buildTools         : '36.0.0'"))
p=build/'build.gradle'
p.write_text(p.read_text().replace('    ndkVersion versions.ndkVersion', '    // Official prebuilt native libraries; no local NDK compilation.'))
p=build/'gradle.properties'
p.write_text(p.read_text().replace('-Xmx4536m','-Xmx2048m')+'\norg.gradle.workers.max=2\norg.gradle.daemon=false\n')
print('Android template ready. Build with tools/build-play.ps1.')
