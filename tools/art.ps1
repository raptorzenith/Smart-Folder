$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Drawing
foreach($name in 'icon','banner','cover'){
 $w,$h=switch($name){icon {512;512} banner {1920;600} cover {600;800}}
 $bmp=[Drawing.Bitmap]::new($w,$h)
 $g=[Drawing.Graphics]::FromImage($bmp)
 $g.SmoothingMode='AntiAlias'
 $g.Clear('#172A46')
 $g.TranslateTransform($(if($name -eq 'banner'){90}else{($w-512)/2}),$(if($name -eq 'icon'){0}else{44}))
 $g.FillPolygon([Drawing.SolidBrush]::new('#4FA1EF'),[Drawing.Point[]]@('56,108','217,108','263,155','456,155','456,394','56,394'))
 $g.FillPolygon([Drawing.SolidBrush]::new('#20C5AB'),[Drawing.Point[]]@('26,207','488,207','456,402','56,402'))
 $pen=[Drawing.Pen]::new([Drawing.Color]::White,20)
 $g.DrawLines($pen,[Drawing.Point[]]@('173,293','231,348','338,247'))
 $g.ResetTransform()
 if($name -ne 'icon'){
  $x,$y,$size=if($name -eq 'banner'){660;160;150}else{50;525;78}
  $g.DrawString('Smart Folder',[Drawing.Font]::new('Segoe UI',$size,1,2),[Drawing.Brushes]::White,$x,$y)
  $g.DrawString('R A P T O R    /    WINDOWS',[Drawing.Font]::new('Segoe UI',28,0,2),[Drawing.Brushes]::Turquoise,($x+10),($y+$size+55))
 }
 $bmp.Save("$pwd\assets\raptor\$name.png",[Drawing.Imaging.ImageFormat]::Png)
 $g.Dispose();$bmp.Dispose()
}
