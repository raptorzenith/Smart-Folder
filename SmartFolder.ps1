param([switch]$Test,[switch]$Capture,[string]$Command,[string]$ProgramDir=$PSScriptRoot)
$ErrorActionPreference='Stop'
$manifest=Get-Content -Raw -Encoding UTF8 -LiteralPath (Join-Path $PSScriptRoot 'raptor.json')
$appInfo=$manifest | ConvertFrom-Json
if($appInfo.id -ne 'smart-folder' -or !$appInfo.version){throw 'Manifeste incorrect'}
$ProgramDir=[IO.Path]::GetFullPath($ProgramDir)
$dataRoot=Join-Path $env:LOCALAPPDATA 'Raptor\smart-folder'
$config=Join-Path $dataRoot 'config\preferences.json'
$history=Join-Path $dataRoot 'data\dernier-tri.json'
Add-Type -AssemblyName System.Windows.Forms,System.Drawing
if(!$Command -and $args.Count){$Command=$args[0]}
switch($Command){
 '--version' {$appInfo.version;exit 0}
 '--raptor-info' {[Console]::OutputEncoding=[Text.UTF8Encoding]::new($false);$manifest;exit 0}
 '--help' {'--version --raptor-info --check-health --open-data-folder --help';exit 0}
 '--check-health' {
  if($PSVersionTable.PSVersion -lt [version]'5.1'){exit 1}
  if(Test-Path -LiteralPath $config){
   try{
    $settings=Get-Content -Raw -Encoding UTF8 -LiteralPath $config | ConvertFrom-Json
    if(!$settings.Rules.Count){exit 1}
    foreach($r in $settings.Rules){if(!$r.Folder -or $r.Days -notmatch '^\d{1,6}$'){exit 1}}
   }catch{exit 1}
  }
  'OK';exit 0
 }
 '--open-data-folder' {}
 '' {}
 default {exit 2}
}
if(!$Test){
 foreach($dir in 'config','data','backups'){[void][IO.Directory]::CreateDirectory((Join-Path $dataRoot $dir))}
 $marker=Join-Path $dataRoot 'migration-v1.done'
 if(!(Test-Path -LiteralPath $marker)){
  foreach($dest in $config,$history){
   $legacy=Join-Path $ProgramDir ([IO.Path]::GetFileName($dest))
   if((Test-Path -LiteralPath $legacy -PathType Leaf) -and !(Test-Path -LiteralPath $dest)){
    $null=Get-Content -LiteralPath $legacy -Raw -Encoding UTF8 | ConvertFrom-Json
    [IO.File]::Copy($legacy,$dest)
   }
  }
  [IO.File]::WriteAllText($marker,'1')
 }
 if($Command -eq '--open-data-folder'){Invoke-Item -LiteralPath $dataRoot;exit 0}
}
[Windows.Forms.Application]::EnableVisualStyles()

function Check-Name($name){
 if($name -notmatch '^[\p{L}\p{N}_-][\p{L}\p{N}_ -]{0,99}$' -or $name -match '^(CON|PRN|AUX|NUL|COM\d|LPT\d)$'){throw "Dossier invalide : $name. Utilisez des lettres, chiffres, espaces, tirets ou {AAAA} et {MM}."}
}
function Read-Rules {
 $grid.EndEdit() | Out-Null
 foreach($row in $grid.Rows){
  if($row.IsNewRow){continue}
  $ext,$pattern,$days,$folder=@($row.Cells | ForEach-Object {([string]$_.Value).Trim()})
  if(!$ext -and !$pattern -and !$days -and !$folder){continue}
  if(!$days){$days='0'}
  if($days -notmatch '^[0-9]{1,6}$'){throw "Âge invalide à la ligne $($row.Index+1)."}
  Check-Name ($folder.Replace('{AAAA}','2026').Replace('{MM}','12'))
  if(!$pattern){$pattern='*'}
  if(!$ext){$ext='*'}
  $null=[Management.Automation.WildcardPattern]::new($pattern,'IgnoreCase').IsMatch('test')
  [pscustomobject]@{Ext=$ext;Pattern=$pattern;Days=[int]$days;Folder=$folder}
 }
}
function Get-Plan($root,$rules,[switch]$Auto){
 $now=Get-Date
 foreach($file in Get-ChildItem -LiteralPath $root -File){
  if($file.Attributes -band [IO.FileAttributes]::ReparsePoint -or $file.Extension -in '.part','.tmp','.crdownload','.download' -or $file.Name.StartsWith('~$')){continue}
  $age=$now-$file.LastWriteTime
  if($Auto -and ($age.TotalSeconds -lt 30 -or ($now-$file.CreationTime).TotalSeconds -lt 30)){continue}
  foreach($rule in $rules){
   $types=$rule.Ext -split '[,; ]+' -replace '^\.',''
   if(('*' -notin $types -and $file.Extension.TrimStart('.') -notin $types) -or $file.Name -notlike $rule.Pattern -or $age.TotalDays -lt $rule.Days){continue}
   $dir=$rule.Folder.Replace('{AAAA}',$file.LastWriteTime.ToString('yyyy')).Replace('{MM}',$file.LastWriteTime.ToString('MM'))
   Check-Name $dir
   $dest=Join-Path $root $dir
   $target=Join-Path $dest $file.Name
   $n=1
   while(Test-Path -LiteralPath $target){
    $target=Join-Path $dest "$($file.BaseName) ($n)$($file.Extension)"
    $n++
   }
   [pscustomobject]@{Source=$file.FullName;Target=$target;Size=$file.Length;Time=$file.LastWriteTimeUtc}
   break
  }
 }
}
function Move-Planned($entry){
 $file=Get-Item -LiteralPath $entry.Source
 if($file.Length -ne $entry.Size -or $file.LastWriteTimeUtc -ne $entry.Time -or ($file.Attributes -band [IO.FileAttributes]::ReparsePoint)){throw 'Fichier modifié depuis la vérification'}
 $dir=[IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($entry.Target))
 if($dir.Attributes -band [IO.FileAttributes]::ReparsePoint){throw 'Lien de dossier refusé'}
 $stream=[IO.File]::Open($entry.Source,'Open','Read','None')
 $stream.Dispose()
 [IO.File]::Move($entry.Source,$entry.Target)
}
$form=New-Object Windows.Forms.Form
$form.Text="Smart Folder $($appInfo.version)"
$form.ClientSize='950,680'
$form.StartPosition='CenterScreen'
$form.FormBorderStyle='FixedSingle'
$form.MaximizeBox=$false
$form.BackColor='#F2F5FA'
$form.ForeColor='#172A46'
$form.Font=New-Object Drawing.Font('Segoe UI',10)
function Add-Control($type,$label,$x,$y,$w,$h){
 $c=New-Object "Windows.Forms.$type"
 $c.SetBounds($x,$y,$w,$h)
 $c.Text=$label
 if($type -eq 'Button'){
  $c.FlatStyle='Flat'
  $c.FlatAppearance.BorderSize=0
  $c.BackColor='#214D85'
  $c.ForeColor='White'
  $c.Cursor='Hand'
 }
 $form.Controls.Add($c)
 return $c
}
$title=Add-Control Label 'Smart Folder' 24 12 400 48
$title.Font=New-Object Drawing.Font('Segoe UI',22,[Drawing.FontStyle]::Bold)
$auto=Add-Control CheckBox 'Tri automatique • toutes les 30 s' 658 23 270 30
$path=Add-Control TextBox '' 28 72 736 30
$path.ReadOnly=$true
$browse=Add-Control Button 'Choisir un dossier' 778 67 144 36
$null=Add-Control Label '01    RÈGLES     /     La première règle applicable gagne. Ajoutez une ligne en bas ou supprimez-la avec Suppr.' 28 122 896 26
$grid=Add-Control DataGridView '' 28 151 894 196
$grid.BackgroundColor='White'
$grid.BorderStyle='None'
$grid.AutoSizeColumnsMode='Fill'
$grid.RowTemplate.Height=28
$grid.ColumnHeadersHeight=34
$grid.AllowUserToOrderColumns=$false
foreach($header in 'Extensions','Nom complet','Âge mini (jours)','Sous-dossier'){
 $i=$grid.Columns.Add($header,$header)
 $grid.Columns[$i].SortMode='NotSortable'
}
$null=Add-Control Label 'Exemple    pdf,docx    •    *facture*    •    7    •    Factures {AAAA}-{MM}         |         Date de dernière modification' 28 355 900 27
$null=Add-Control Label '02    APERÇU ET RÉSULTATS' 28 403 222 28
$undo=Add-Control Button 'Annuler le dernier tri' 252 390 214 38
$undo.BackColor='#70518E'

$undo.Enabled=Test-Path -LiteralPath $history
$save=Add-Control Button 'Enregistrer' 478 390 136 38
$preview=Add-Control Button 'Analyser' 626 390 136 38
$move=Add-Control Button 'Trier maintenant' 774 390 148 38
$move.BackColor='#007568'
$list=Add-Control ListView '' 28 441 894 184
$list.View='Details'
$list.FullRowSelect=$true
$null=$list.Columns.Add('Fichier',290)
$null=$list.Columns.Add('Destination',365)
$null=$list.Columns.Add('État',210)
$status=Add-Control Label 'Choisissez un dossier pour commencer.' 28 638 898 36
$timer=New-Object Windows.Forms.Timer
$timer.Interval=30000
function Save-Settings {
 $rules=@(Read-Rules)
 if(!$rules.Count){throw 'Ajoutez une règle.'}
 if(!$Test){@{Root=$path.Text;Rules=$rules} | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $config -Encoding UTF8}
 $status.Text='Règles enregistrées.'
 return $rules
}
function Save-History($items){
 if($items.Count){
  $json=ConvertTo-Json -InputObject @($items) -Depth 4
  [IO.File]::WriteAllText("$history.tmp",$json)
  if([IO.File]::Exists($history)){[IO.File]::Replace("$history.tmp",$history,"$history.bak");[IO.File]::Delete("$history.bak")}
  else{[IO.File]::Move("$history.tmp",$history)}
 }else{[IO.File]::Delete($history)}
 $undo.Enabled=($items.Count -gt 0)
}
function Undo-Sort {
 $auto.Checked=$false
 $items=@(Get-Content -LiteralPath $history -Raw -Encoding UTF8 | ConvertFrom-Json | ForEach-Object {$_})
 $root=[IO.Path]::GetDirectoryName($items[0].Source)
 if(!$Test -and [Windows.Forms.MessageBox]::Show("Remettre $($items.Count) fichier(s) dans $root ? Le tri automatique restera arrêté.",'Annuler le dernier tri','YesNo') -ne 'Yes'){return}
 $list.Items.Clear()
 $pending=@()
 foreach($p in $items){
  $row=$list.Items.Add([IO.Path]::GetFileName($p.Target))
  $null=$row.SubItems.Add($p.Source)
  $cell=$row.SubItems.Add('')
  try{
   $parent=[IO.Path]::GetDirectoryName($p.Target)
   if([IO.Path]::GetDirectoryName($p.Source) -ne $root -or [IO.Path]::GetDirectoryName($parent) -ne $root -or ((Get-Item -LiteralPath $parent).Attributes -band [IO.FileAttributes]::ReparsePoint)){throw 'Chemin invalide'}
   if(Test-Path -LiteralPath $p.Source){throw 'Nom déjà occupé'}
   $file=Get-Item -LiteralPath $p.Target
   if($file.Length -ne $p.Size -or $file.LastWriteTimeUtc.Ticks -ne $p.Ticks -or ($file.Attributes -band [IO.FileAttributes]::ReparsePoint)){throw 'Fichier modifié'}
   [IO.File]::Move($p.Target,$p.Source)
   $cell.Text='Restauré'
  }catch{$pending+=$p;$cell.Text=$_.Exception.Message}
 }
 Save-History $pending
 $status.Text="$($items.Count-$pending.Count) fichier(s) restauré(s) • $($pending.Count) restant(s) à restaurer."
}
$undo.Add_Click({try{Undo-Sort}catch{$status.Text=$_.Exception.Message}})
function Run-Sort($mode){
 try{
  if(!$path.Text -or !(Test-Path -LiteralPath $path.Text -PathType Container)){throw 'Choisissez un dossier accessible.'}
  if($path.Text -in $PSScriptRoot,$ProgramDir,$dataRoot,(Split-Path $config),(Join-Path $dataRoot 'data')){throw 'Choisissez un autre dossier que celui du logiciel.'}
  if($mode -eq 'auto'){$rules=$script:activeRules}else{$rules=@(Save-Settings)}
  $plan=@(Get-Plan $path.Text $rules -Auto:($mode -eq 'auto'))
  $list.Items.Clear()
  foreach($p in $plan){
   $item=$list.Items.Add([IO.Path]::GetFileName($p.Source))
   $null=$item.SubItems.Add($p.Target.Substring($path.Text.TrimEnd('\').Length+1))
   $null=$item.SubItems.Add('Prévu')
  }
  $status.Text="$($plan.Count) fichier(s) à déplacer • $(Get-Date -Format HH:mm:ss)"
  if(!$plan.Count -or $mode -eq 'preview'){return}
  if($mode -eq 'manual' -and [Windows.Forms.MessageBox]::Show("Déplacer les $($plan.Count) fichier(s) de cet aperçu ?",'Smart Folder','YesNo') -ne 'Yes'){return}
  $done=0; $moved=@()
  for($i=0;$i -lt $plan.Count;$i++){
   $cell=$list.Items[$i].SubItems[2]
   try{$p=$plan[$i];Move-Planned $p;$moved+=[pscustomobject]@{Source=$p.Source;Target=$p.Target;Size=$p.Size;Ticks=$p.Time.Ticks};$cell.Text='Déplacé';$done++}catch{$cell.Text=$_.Exception.Message}
  }
  if($done){Save-History $moved}
  $status.Text="$done déplacement(s) • $($plan.Count-$done) échec(s) • $(Get-Date -Format HH:mm:ss)"
  if($done -lt $plan.Count){$auto.Checked=$false}
 }catch{$auto.Checked=$false;$status.Text=$_.Exception.Message}
}
$browse.Add_Click({
 $dialog=New-Object Windows.Forms.FolderBrowserDialog
 if($dialog.ShowDialog() -eq 'OK'){$path.Text=$dialog.SelectedPath;Run-Sort 'preview'}
 $dialog.Dispose()
})
$save.Add_Click({try{$null=Save-Settings}catch{$status.Text=$_.Exception.Message}})
$preview.Add_Click({Run-Sort 'preview'})
$move.Add_Click({Run-Sort 'manual'})
$timer.Add_Tick({Run-Sort 'auto'})
$auto.Add_CheckedChanged({
 if($auto.Checked){
  Run-Sort 'preview'
  if(!$auto.Checked){return}
  if([Windows.Forms.MessageBox]::Show("Trier automatiquement les fichiers existants et futurs dans $($path.Text) tant que cette fenêtre reste ouverte ?",'Smart Folder','YesNo') -ne 'Yes'){$auto.Checked=$false;return}
  $script:activeRules=@(Read-Rules)
 }
 foreach($control in $grid,$browse,$save,$preview,$move){$control.Enabled=!$auto.Checked}
 $timer.Enabled=$auto.Checked
})
if(!$Test -and (Test-Path -LiteralPath $config)){
 $prefs=Get-Content -LiteralPath $config -Raw | ConvertFrom-Json
 if(!$prefs.Rules.Count){throw "Configuration vide. Consultez docs/RAPTOR_HUB.md."}
 $path.Text=$prefs.Root
 foreach($r in $prefs.Rules){$null=$grid.Rows.Add($r.Ext,$r.Pattern,[string]$r.Days,$r.Folder)}
}else{
 foreach($line in 'jpg,jpeg,png,gif,webp,bmp,heic|Images','pdf,doc,docx,txt,xlsx,pptx,odt,csv|Documents','mp4,mkv,avi,mov,webm|Vidéos','mp3,wav,flac,ogg|Musique','zip,rar,7z,tar,gz|Archives'){
  $a,$b=$line.Split('|')
  $null=$grid.Rows.Add($a,'*','0',$b)
 }
}
if($Test){
 $temp=Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString())
 $null=New-Item -ItemType Directory $temp
 try{
  $path.Text=$temp
  $grid.Rows.Insert(0,'pdf','*facture*','7','Factures {AAAA}-{MM}')
  $sample=New-Item -ItemType File "$temp\Facture.PDF"
  $sample.LastWriteTime=(Get-Date).AddDays(-10)
  $null=New-Item -ItemType File "$temp\test.jpg","$temp\note.pdf","$temp\inconnu.xyz"
  Run-Sort 'preview'
  if($Capture){
   $path.Text='Tests'
   $form.Show()
   [Windows.Forms.Application]::DoEvents()

   $surface=New-Object Drawing.Bitmap($form.Width,$form.Height)
   $form.DrawToBitmap($surface,[Drawing.Rectangle]::new(0,0,$form.Width,$form.Height))
   $surface.Save("$PSScriptRoot\assets\raptor\screenshots\tri.png",[Drawing.Imaging.ImageFormat]::Png)
   $surface.Dispose()
   $form.Hide()
   $path.Text=$temp
  }
  if($list.Items.Count -ne 3){throw $status.Text}
  $rules=@(Read-Rules)
  $plan=@(Get-Plan $temp $rules)
  if(!($plan.Target -match 'Factures \d{4}-\d{2}\\Facture.PDF')){throw 'date'}
  if(@(Get-Plan $temp $rules -Auto).Count){throw 'auto'}
  foreach($p in $plan){Move-Planned $p}
  $null=New-Item -ItemType File "$temp\test.jpg"
  $p=Get-Plan $temp $rules
  if(!$p.Target.EndsWith('test (1).jpg')){throw 'collision'}
  Move-Planned $p
  $history=Join-Path $temp 'test.json'
  Save-History @([pscustomobject]@{Source=$p.Source;Target=$p.Target;Size=$p.Size;Ticks=$p.Time.Ticks})
  $null=New-Item -ItemType File $p.Source
  Undo-Sort
  if(!$undo.Enabled -or !(Test-Path $p.Target)){throw 'conflit'}
  Remove-Item -LiteralPath $p.Source
  Undo-Sort
  if($undo.Enabled -or !(Test-Path $p.Source) -or !(Test-Path "$temp\Images\test.jpg")){throw 'annulation'}
  Save-History @($plan | Where-Object Source -NotLike '*.jpg' | ForEach-Object {[pscustomobject]@{Source=$_.Source;Target=$_.Target;Size=$_.Size;Ticks=$_.Time.Ticks}})
  Undo-Sort
  if($undo.Enabled -or !(Test-Path "$temp\Facture.PDF") -or !(Test-Path "$temp\note.pdf")){throw 'lot'}
  foreach($f in Get-ChildItem -LiteralPath $temp -File){$f.CreationTime=(Get-Date).AddDays(-1);$f.LastWriteTime=(Get-Date).AddDays(-12)}
  $script:activeRules=$rules
  Run-Sort 'auto'
  if(!$undo.Enabled){throw $status.Text}
  Undo-Sort
  if($undo.Enabled -or @(Get-Plan $temp $rules).Count -ne 3){throw 'auto undo'}
  'OK'
 }finally{Remove-Item -LiteralPath $temp -Recurse -Force}
}else{
 $null=@(Read-Rules)
 if($env:SMART_FOLDER_SMOKE -eq '1'){
  $closer=New-Object Windows.Forms.Timer
  $closer.Interval=5000
  $closer.Add_Tick({$closer.Stop();$form.Close()})
  $form.Add_Shown({$closer.Start()})
 }
 [void]$form.ShowDialog()
}
$form.Dispose()
