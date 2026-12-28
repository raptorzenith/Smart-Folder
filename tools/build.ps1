param([string]$Tag,[switch]$Sync)
$ErrorActionPreference='Stop'
Set-Location "$PSScriptRoot/.."
$m=Get-Content raptor.json -Raw | ConvertFrom-Json
$v=$m.version
if($v -cnotmatch '^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)(-(beta|alpha|nightly)\.(0|[1-9]\d*))?$'){throw 'SemVer'}
$channel=if($Matches[5]){$Matches[5]}else{'stable'}
$files=@("SmartFolder-Portable-x64-v$v.exe","SmartFolder-Portable-x64-v$v.zip","SmartFolder-Setup-x64-v$v.exe")
if($Sync){
 $m.distribution.releaseTag="v$v"
 $m.channel=$m.status=$channel
 0..2 | ForEach-Object {$m.distribution.packages[$_].filename=$files[$_]}
 $m | ConvertTo-Json -Depth 10 | Set-Content raptor.json -Encoding utf8
}
if(($Tag -and $Tag -cne "v$v") -or $m.distribution.releaseTag -cne "v$v" -or $m.channel -cne $channel -or $m.status -cne $channel -or !(Select-String -Path CHANGELOG.md -SimpleMatch -Pattern "## $v ")){throw 'Version mismatch'}
if($m.id -cne 'smart-folder' -or $m.schemaVersion -ne '1.0' -or $m.repository -cne 'raptorzenith/Smart-Folder' -or $m.type -ne 'desktop' -or $m.category -ne 'utilities' -or !$m.description.fr -or !$m.description.en -or $m.distribution.packages.Count -ne 3){throw 'Manifest'}
if($m.name -cne 'Smart Folder' -or $m.author -cne 'RaptorZenith' -or $m.publisher -cne 'RAPTOR' -or $m.license -ne 'MIT' -or $m.website -ne 'https://www.raptordev.eu' -or $m.distribution.provider -ne 'github-releases' -or ($m.platforms -join ',') -ne 'windows-x64' -or ($m.languages -join ',') -ne 'fr'){throw 'Metadata'}
if($m.assets.icon -ne 'assets/raptor/icon.png' -or $m.assets.banner -ne 'assets/raptor/banner.png' -or $m.assets.cover -ne 'assets/raptor/cover.png' -or !$m.assets.screenshots.Count){throw 'Assets'}
foreach($a in $m.assets.screenshots){if($a -notmatch '^assets/raptor/screenshots/[a-z0-9-]+\.png$'){throw 'Screenshot'}}
foreach($key in 'portable','installable','launchable','updatable','uninstallable','repairable','requiresAdmin','offline'){
 if($m.capabilities.$key -isnot [bool]){throw $key}
}
foreach($a in @($m.assets.icon,$m.assets.banner,$m.assets.cover)+$m.assets.screenshots){if(!(Test-Path -LiteralPath $a -PathType Leaf)){throw "Missing $a"}}
foreach($i in 0..2){
 $p=$m.distribution.packages[$i]
 if($p.filename -cne $files[$i] -or $p.executable -cne 'smart-folder.exe' -or $p.platform -ne 'windows-x64' -or $p.format -ne $files[$i].Split('.')[-1]){throw 'Package'}
}
$out=Join-Path $PWD "dist\v$v"
$work=Join-Path $PWD "dist\build-$([guid]::NewGuid())"
$null=New-Item -ItemType Directory -Force $out,$work,"$work\package"
$csc="$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
$version=$v.Split('-')[0]
"[assembly:System.Reflection.AssemblyFileVersion(""$version.0"")][assembly:System.Reflection.AssemblyInformationalVersion(""$v"")]" | Set-Content "$work\version.cs"
$exe="$out\$($files[0])"
$setup="$out\$($files[2])"
& $csc /nologo /platform:x64 /target:exe "/out:$exe" /resource:SmartFolder.ps1,SmartFolder.ps1 /resource:raptor.json,raptor.json tools\Launcher.cs "$work\version.cs"
if($LASTEXITCODE){throw 'Portable'}
& $csc /nologo /platform:x64 /target:exe /define:SETUP "/out:$setup" "/resource:$exe,portable" tools\Launcher.cs "$work\version.cs"
if($LASTEXITCODE){throw 'Setup'}
Copy-Item $exe "$work\package/smart-folder.exe"
Copy-Item README.md,README.en.md,RAPTOR_HUB_STATUS.md,LICENSE,CHANGELOG.md,raptor.json,assets,docs "$work\package" -Recurse
$null=New-Item -ItemType Directory "$work\package\tools"
Copy-Item tools/catalog-v1.schema.json "$work\package\tools"
[IO.Compression.ZipFile]::CreateFromDirectory("$work\package","$work\package.zip")
Copy-Item "$work\package.zip" "$out\$($files[1])" -Force
Copy-Item raptor.json,CHANGELOG.md $out
$entry=[ordered]@{
 id=$m.id;name=$m.name;author=$m.author;category='Utilitaires';fr=$m.description.fr;en=$m.description.en
 type='portable';platform='win-x64';version=$v;channel=(Get-Culture).TextInfo.ToTitleCase($channel)
 page="$($m.website)/";url="https://github.com/$($m.repository)/releases/download/v$v/$($files[0])"
 bytes=(Get-Item $exe).Length;sha256=(Get-FileHash $exe).Hash
}
$entry | ConvertTo-Json | Set-Content "$out\catalog-entry.json"
if((Get-FileHash tools/catalog-v1.schema.json).Hash -ne '8126BE5AC4BD6B93B5368C870E313B4CFB3476760EE716791D23BFE26ADAFCF7'){throw 'Schema pin'}
$sample=@{schema=1;revision=1;apps=@($entry)} | ConvertTo-Json -Depth 6
if(!(Test-Json -Json $sample -SchemaFile tools/catalog-v1.schema.json)){throw 'Invalid catalog entry'}
$payload=$files+@('raptor.json','CHANGELOG.md','catalog-entry.json')
$payload | ForEach-Object {"$((Get-FileHash "$out\$_").Hash)  $_"} | Set-Content "$out\SHA256SUMS.txt" -Encoding ascii
& "$PSScriptRoot/test.ps1" $out
if((Resolve-Path $work).Path.StartsWith("$pwd\dist\build-")){Remove-Item -LiteralPath $work -Recurse -Force}
Write-Output "Validated $out"
