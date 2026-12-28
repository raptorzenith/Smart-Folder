using System;
using System.IO;
using System.Diagnostics;
using System.Reflection;
using System.Windows.Forms;
using System.Threading;
class SmartFolder {
    static void Extract(string name,string path) {
        using(var input=Assembly.GetExecutingAssembly().GetManifestResourceStream(name))
        using(var output=File.Open(path,FileMode.CreateNew)) input.CopyTo(output);
    }
    static int Run(string path,string args) {
        using(var p=Process.Start(new ProcessStartInfo(path,args){UseShellExecute=false})) {
            p.WaitForExit();
            return p.ExitCode;
        }
    }
    [STAThread] static int Main(string[] args) {
        try {
#if SETUP
            bool interactive=args.Length==0;
            string op=interactive?"--install":args[0];
            if(args.Length>2 || (op!="--install" && op!="--uninstall" && op!="--restore")) return 2;
            string dir=Path.GetFullPath(args.Length==2?args[1]:Path.Combine(Environment.GetEnvironmentVariable("LOCALAPPDATA"),@"Programs\Raptor\Smart-Folder"));
            if(interactive) {
                using(var dialog=new FolderBrowserDialog()){
                    dialog.Description="Smart Folder - dossier d'installation (Annuler pour quitter)";
                    Directory.CreateDirectory(dir);
                    dialog.SelectedPath=dir;
                    if(dialog.ShowDialog()!=DialogResult.OK) return 2;
                    dir=dialog.SelectedPath;
                }
            }
            string dest=Path.Combine(dir,"smart-folder.exe"), backup=dest+".previous";
            string marker=Path.Combine(dir,".smart-folder-install");
            using(var gate=new Mutex(false,@"Local\Raptor.SmartFolder")) {
                if(!gate.WaitOne(0)) return 3;
                bool owned=File.Exists(marker) && File.ReadAllText(marker)=="smart-folder";
                if(!owned && (File.Exists(dest)||File.Exists(backup)||File.Exists(marker)||op!="--install")) return 4;
                if(op=="--uninstall") {
                    File.Delete(dest); File.Delete(backup); File.Delete(marker);
                    return 0;
                }
                Directory.CreateDirectory(dir);
                string temp=Path.Combine(dir,Guid.NewGuid()+".exe");
                try {
                    if(op=="--restore") File.Copy(backup,temp);
                    else Extract("portable",temp);
                    if(Run(temp,"--check-health")!=0) return 1;
                    if(!owned) File.WriteAllText(marker,"smart-folder");
                    bool update=File.Exists(dest);
                    if(update) File.Replace(temp,dest,backup);
                    else File.Move(temp,dest);
                    try {
                        if(Run(dest,"--check-health")!=0) throw new Exception("Health check failed");
                    } catch {
                        if(update) File.Replace(backup,dest,null);
                        else File.Delete(dest);
                        throw;
                    }
                } finally {File.Delete(temp);}
                if(interactive) MessageBox.Show("Smart Folder installé dans "+dir);
                return 0;
            }
#else
            string option=args.Length==0?"":args[0];
            if(args.Length>1 || Array.IndexOf(new[]{"","--version","--help","--check-health","--raptor-info","--open-data-folder","--self-test"},option)<0) return 2;
            using(var gate=new Mutex(false,@"Local\Raptor.SmartFolder")) {
                if(option=="" && !gate.WaitOne(0)) return 3;
                string dir=Path.Combine(Path.GetTempPath(),Guid.NewGuid().ToString());
                Directory.CreateDirectory(dir);
                try {
                    foreach(string name in new[]{"SmartFolder.ps1","raptor.json"}) Extract(name,Path.Combine(dir,name));
                    string cmd=option==""?"":option=="--self-test"?" -Test":" -Command:"+option;
                    string root=Path.GetDirectoryName(Assembly.GetExecutingAssembly().Location);
                    return Run(Path.Combine(Environment.SystemDirectory,@"WindowsPowerShell\v1.0\powershell.exe"),
                        "-NoProfile -STA -ExecutionPolicy Bypass -File \""+Path.Combine(dir,"SmartFolder.ps1")+"\" -ProgramDir \""+Path.Combine(root,".")+"\""+cmd);
                } finally {Directory.Delete(dir,true);}
            }
#endif
        } catch(Exception e) {
            if(args.Length==0) MessageBox.Show(e.Message,"Smart Folder");
            else Console.Error.WriteLine(e.GetType().Name);
            return 1;
        }
    }
}
