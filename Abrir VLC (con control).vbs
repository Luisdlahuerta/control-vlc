Set objShell = CreateObject("WScript.Shell")

' Ruta a VLC - cambia si esta instalado en otro sitio
rutaVLC = "C:\Program Files\VideoLAN\VLC\vlc.exe"

' Comprobar ruta alternativa (32 bits)
Set fso = CreateObject("Scripting.FileSystemObject")
If Not fso.FileExists(rutaVLC) Then
    rutaVLC = "C:\Program Files (x86)\VideoLAN\VLC\vlc.exe"
End If

comando = """" & rutaVLC & """ --extraintf http --http-host 127.0.0.1 --http-port 8080 --http-password vlcremoto"
objShell.Run comando, 1, False
