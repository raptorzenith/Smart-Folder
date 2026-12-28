param($out)
$ErrorActionPreference='Stop'
$root=Join-Path ([IO.Path]::GetTempPath()) "smart-folder-$([guid]::NewGuid())"
$old=$env:LOCALAPPDATA
$env:LOCALAPPDATA=$root
try {
 $null=New-Item -ItemType Directory $root
 $m=Get-Content "$out/raptor.json" -Raw | ConvertFrom-Json
 $exe,$zip,$setup=$m.distribution.packages | ForEach-Object {Join-Path $out $_.filename}
 foreach($line in Get-Content "$out/SHA256SUMS.txt"){
  $hash,$file=$line -split '  '
  if((Get-FileHash "$out/$file").Hash -cne $hash){throw $file}
 }
 $archive=[IO.Compression.ZipFile]::OpenRead($zip)
 try{
  foreach($e in $archive.Entries){
   if($e.FullName -match '(^[\\/]|:|(^|[\\/])\.\.([\\/]|$))' -or $e.Length -gt 20MB){throw 'Unsafe path or size'}
  }
 }finally{$archive.Dispose()}
 [IO.Compression.ZipFile]::ExtractToDirectory($zip,"$root/portable")
 $app="$root/portable/smart-folder.exe"
 if((Get-FileHash $app).Hash -ne (Get-FileHash $exe).Hash){throw 'Archive'}
 if((& $app --version) -cne $m.version){throw 'Version'}
 if(((& $app --raptor-info | Out-String) | ConvertFrom-Json).id -ne $m.id){throw 'Info'}
 & $app --self-test
 if($LASTEXITCODE){throw 'Self test'}
 $dir="$root/installation test"
 $installed="$dir/smart-folder.exe"
 & $setup --install $dir
 if($LASTEXITCODE -or !(Test-Path $installed)){throw 'Install'}
 '{"Root":"","Rules":[{"Folder":"Images","Pattern":"*","Days":0,"Ext":"jpg"}]}' | Set-Content "$dir/preferences.json"
 '[]' | Set-Content "$dir/dernier-tri.json"
 $env:SMART_FOLDER_SMOKE="1"
 $proc=Start-Process $installed -PassThru -WindowStyle Hidden
 Remove-Item Env:SMART_FOLDER_SMOKE
 $config="$root/Raptor/smart-folder/config/preferences.json"
 try{
  for($i=0;$i -lt 50;$i++){
   Start-Sleep -Milliseconds 200
   if($proc.HasExited){throw "Launch $($proc.ExitCode)"}
   if((Test-Path $config) -and $i -gt 10){break}
  }
  if(!(Test-Path "$root/Raptor/smart-folder/data/dernier-tri.json")){throw 'Migration'}
  & $setup --install $dir
  if($LASTEXITCODE -ne 3){throw 'Running'}
 }finally{if(!$proc.WaitForExit(15000)){throw "Timeout"};if($proc.ExitCode){throw "Launch failed"}}
 $hash=(Get-FileHash $config).Hash
 & $setup --install $dir
 if($LASTEXITCODE -or !(Test-Path "$installed.previous")){throw 'Update'}
 & $setup --restore $dir
 if($LASTEXITCODE -or (& $installed --version) -ne $m.version){throw 'Restore'}
 & $setup --uninstall $dir
 if($LASTEXITCODE -or (Test-Path $installed) -or (Get-FileHash $config).Hash -ne $hash){throw 'Uninstall'}
 $validConfig=[IO.File]::ReadAllBytes($config)
 'bad json' | Set-Content $config
 & $app --check-health
 if(!$LASTEXITCODE){throw 'Bad config accepted'}
 [IO.File]::WriteAllBytes($config,$validConfig)
 & $app --check-health
 if($LASTEXITCODE){throw 'Health check failed after restoring valid preferences'}
}finally{
 $env:LOCALAPPDATA=$old
 if((Resolve-Path $root).Path.StartsWith((Join-Path ([IO.Path]::GetTempPath()) 'smart-folder-'))){Remove-Item -LiteralPath $root -Recurse -Force}
}
