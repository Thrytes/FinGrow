using System;
using System.Diagnostics;
using System.IO;
using System.Net;
using System.Reflection;
using System.Threading;
using System.Windows.Forms;

namespace FinGrow
{
    static class Program
    {
        private static HttpListener listener;
        private static string outDir;
        private static Assembly currentAssembly;
        private static string logPath;

        public static void Log(string message)
        {
            try
            {
                if (logPath == null)
                {
                    logPath = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "FinGrow.log");
                }
                File.AppendAllText(logPath, "[" + DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") + "] " + message + Environment.NewLine);
            }
            catch { }
        }

        [STAThread]
        static void Main()
        {
            Log("=== FinGrow Desktop Launch ===");
            currentAssembly = Assembly.GetExecutingAssembly();
            outDir = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "out");

            int port = 4173;
            string url = "http://127.0.0.1:" + port + "/";


            for (int p = 4173; p < 4200; p++)
            {
                if (p == 4175) continue;
                try
                {
                    HttpListener testListener = new HttpListener();
                    testListener.Prefixes.Add("http://127.0.0.1:" + p + "/");
                    testListener.Start();
                    port = p;
                    listener = testListener;
                    url = "http://127.0.0.1:" + port + "/";
                    Log("Bound HTTP listener to " + url);
                    break;
                }
                catch (Exception ex)
                {
                    Log("Failed to bind port " + p + ": " + ex.Message);
                }
            }

            if (listener == null)
            {
                Log("ERROR: Unable to bind any port between 4173 and 4199.");
                MessageBox.Show("Unable to start local FinGrow server.", "FinGrow Error", MessageBoxButtons.OK, MessageBoxIcon.Error);
                return;
            }

            Thread serverThread = new Thread(RunServer);
            serverThread.IsBackground = true;
            serverThread.Start();
            Log("Server thread started.");

            LaunchWindow(url, true);
        }

        static bool IsServerAlive(string url)
        {
            try
            {
                HttpWebRequest req = (HttpWebRequest)WebRequest.Create(url);
                req.Timeout = 800;
                using (HttpWebResponse resp = (HttpWebResponse)req.GetResponse())
                {
                    return resp.StatusCode == HttpStatusCode.OK;
                }
            }
            catch
            {
                return false;
            }
        }

        static void RunServer()
        {
            Log("RunServer loop entered.");
            while (listener != null && listener.IsListening)
            {
                try
                {
                    HttpListenerContext context = listener.GetContext();
                    Log("Received request: " + context.Request.RawUrl);
                    ThreadPool.QueueUserWorkItem((c) => HandleRequest((HttpListenerContext)c), context);
                }
                catch (Exception ex)
                {
                    Log("RunServer exception: " + ex.Message);
                    break;
                }
            }
            Log("RunServer loop exited.");
        }

        static void HandleRequest(HttpListenerContext context)
        {
            try
            {
                string rawUrl = context.Request.RawUrl;
                Log("Handling request: " + rawUrl);
                if (string.IsNullOrEmpty(rawUrl) || rawUrl == "/") rawUrl = "/index.html";
                int qIdx = rawUrl.IndexOf('?');
                if (qIdx >= 0) rawUrl = rawUrl.Substring(0, qIdx);
                string fileName = Uri.UnescapeDataString(rawUrl.TrimStart('/')).Replace('\\', '/');

                byte[] data = GetFileBytes(fileName);
                if (data == null && !fileName.Contains("."))
                {
                    fileName = "index.html";
                    data = GetFileBytes(fileName);
                }

                if (data != null)
                {
                    Log("Serving " + fileName + " (" + data.Length + " bytes)");
                    context.Response.StatusCode = 200;
                    context.Response.ContentType = GetMimeType(fileName);
                    context.Response.ContentLength64 = data.Length;
                    context.Response.OutputStream.Write(data, 0, data.Length);
                }
                else
                {
                    Log("File not found: " + fileName);
                    context.Response.StatusCode = 404;
                }
            }
            catch (Exception ex)
            {
                Log("HandleRequest exception: " + ex.Message);
            }
            finally
            {
                try { context.Response.Close(); } catch { }
            }
        }

        static byte[] GetFileBytes(string fileName)
        {
            if (!string.IsNullOrEmpty(outDir) && Directory.Exists(outDir))
            {


                if (!string.IsNullOrWhiteSpace(fileName) &&
                    !Path.IsPathRooted(fileName) &&
                    !fileName.Contains(".."))
                {
                    string root = Path.GetFullPath(outDir).TrimEnd(Path.DirectorySeparatorChar) + Path.DirectorySeparatorChar;
                    string diskPath = Path.GetFullPath(Path.Combine(outDir, fileName));
                    if (diskPath.StartsWith(root, StringComparison.OrdinalIgnoreCase) && File.Exists(diskPath))
                    {
                        return File.ReadAllBytes(diskPath);
                    }
                }
            }

            try
            {
                using (Stream stream = currentAssembly.GetManifestResourceStream(fileName))
                {
                    if (stream != null)
                    {
                        byte[] buffer = new byte[stream.Length];
                        stream.Read(buffer, 0, buffer.Length);
                        return buffer;
                    }
                }
            }
            catch { }

            return null;
        }

        static string GetMimeType(string fileName)
        {
            string ext = Path.GetExtension(fileName).ToLowerInvariant();
            switch (ext)
            {
                case ".html": return "text/html; charset=utf-8";
                case ".js": return "application/javascript; charset=utf-8";
                case ".css": return "text/css; charset=utf-8";
                case ".png": return "image/png";
                case ".svg": return "image/svg+xml";
                case ".ico": return "image/x-icon";
                case ".json": return "application/json; charset=utf-8";
                default: return "application/octet-stream";
            }
        }

        static void LaunchWindow(string url, bool waitForExit)
        {
            string edgePath = FindBrowser();
            string userDataDir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "FinGrow", "WebViewData");
            if (!Directory.Exists(userDataDir))
            {
                Directory.CreateDirectory(userDataDir);
            }

            Log("Launching browser: " + (edgePath ?? "default") + " pointing to " + url);
            Process p = null;
            if (!string.IsNullOrEmpty(edgePath) && File.Exists(edgePath))
            {
                ProcessStartInfo psi = new ProcessStartInfo();
                psi.FileName = edgePath;
                psi.Arguments = "--app=\"" + url + "\" --window-size=1366,850 --user-data-dir=\"" + userDataDir + "\"";
                psi.UseShellExecute = false;

                try
                {
                    p = Process.Start(psi);
                    if (p != null) Log("Process started successfully. PID: " + p.Id);
                }
                catch (Exception ex)
                {
                    Log("Process.Start failed: " + ex.Message + ", falling back to default browser...");
                    Process.Start(url);
                }
            }
            else
            {
                Process.Start(url);
            }

            if (waitForExit)
            {
                if (p != null)
                {
                    try
                    {
                        Log("Waiting for browser window to close (PID: " + p.Id + ")...");
                        p.WaitForExit();
                        Log("Browser window exited. Code: " + p.ExitCode);
                    }
                    catch (Exception ex)
                    {
                        Log("WaitForExit exception: " + ex.Message);
                    }
                }
                else
                {
                    Thread.Sleep(Timeout.Infinite);
                }

                try
                {
                    if (listener != null)
                    {
                        listener.Stop();
                        listener.Close();
                        Log("HTTP server listener stopped.");
                    }
                }
                catch { }
            }
        }

        static string FindBrowser()
        {
            string[] candidates = new string[]
            {
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86), @"Microsoft\Edge\Application\msedge.exe"),
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles), @"Microsoft\Edge\Application\msedge.exe"),
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), @"Microsoft\Edge\Application\msedge.exe"),
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles), @"Google\Chrome\Application\chrome.exe"),
                Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFilesX86), @"Google\Chrome\Application\chrome.exe")
            };

            foreach (string path in candidates)
            {
                if (File.Exists(path)) return path;
            }
            return null;
        }
    }
}
