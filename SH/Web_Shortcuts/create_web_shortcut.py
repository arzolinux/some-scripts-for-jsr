#!/usr/bin/env python3


#this script creates a webshortcut (accebible from rofi menu)
import os
import subprocess
import urllib.request
import urllib.parse
import configparser
from pathlib import Path


ROFI_THEME = Path.home() / "SH/Web_Shortcuts/input.rasi"
ICON_DIR = Path.home() / ".local/share/icons/web_shortcuts"
APP_DIR = Path.home() / ".local/share/applications"

ICON_DIR.mkdir(parents=True, exist_ok=True)
APP_DIR.mkdir(parents=True, exist_ok=True)

def notify(summary, body):
    subprocess.run(["notify-send", summary, body])

def run_rofi(prompt, items=None, lines=0, message=None):
    """
    Generic Rofi wrapper.
    If items is None, it acts as an input box (dmenu).
    If items is a list, it acts as a selection menu.
    """
    cmd = ["rofi", "-dmenu", "-p", prompt, "-theme", str(ROFI_THEME)]
    
    if lines > 0:
        cmd.extend(["-l", str(lines)])
    else:
        cmd.extend(["-l", "0"])

    if message:
        cmd.extend(["-mesg", message])

    input_bytes = b""
    if items:
        input_bytes = "\n".join(items).encode("utf-8")

    try:
        result = subprocess.run(
            cmd,
            input=input_bytes,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            check=False
        )
        output = result.stdout.decode("utf-8").strip()
        return output if output else None
    except Exception as e:
        notify("Error", f"Rofi failed: {e}")
        return None

def create_shortcut():

    url = run_rofi("Website URL", lines=0)
    if not url: return

    if not url.startswith("http://") and not url.startswith("https://"):
        url = "https://" + url

    try:
        parsed_url = urllib.parse.urlparse(url)
        domain = parsed_url.netloc
        if domain.startswith("www."): domain = domain[4:]
        default_name = domain.split('.')[0].capitalize()
    except:
        default_name = "Website"

    name_input = run_rofi(f"Name (Default: {default_name})", lines=0)
    name = name_input if name_input else default_name


    icon_filename = f"{name.lower().replace(' ', '_')}.png"
    icon_path = ICON_DIR / icon_filename
    
    try:
        icon_domain = urllib.parse.urlparse(url).netloc
        icon_url = f"https://www.google.com/s2/favicons?domain={icon_domain}&sz=128"
        urllib.request.urlretrieve(icon_url, icon_path)
    except Exception as e:
        pass 


    desktop_entry_name = f"web-{name.lower().replace(' ', '-')}.desktop"
    desktop_file_path = APP_DIR / desktop_entry_name
    
    desktop_content = f"""[Desktop Entry]
Type=Application
Name={name}
Comment=Open {name}
Exec=xdg-open {url}
Icon={icon_path}
Terminal=false
Categories=Network;WebBrowser;
"""
    try:
        with open(desktop_file_path, "w") as f:
            f.write(desktop_content)
        subprocess.run(["update-desktop-database", str(APP_DIR)], check=False)
        notify("Success", f"Shortcut '{name}' created!")
    except Exception as e:
        notify("Error", f"Failed to create shortcut: {e}")

def get_shortcuts():
    """Returns a list of tuples (name, filepath, iconpath)"""
    shortcuts = []
    for f in APP_DIR.glob("web-*.desktop"):
        try:
            config = configparser.ConfigParser(interpolation=None)
            config.read(f)
            if "Desktop Entry" in config:
                name = config["Desktop Entry"].get("Name", f.stem)
                icon = config["Desktop Entry"].get("Icon", "")
                shortcuts.append({
                    "name": name,
                    "path": f,
                    "icon": icon
                })
        except:
            continue
    return sorted(shortcuts, key=lambda x: x["name"])

def delete_shortcut():
    shortcuts = get_shortcuts()
    if not shortcuts:
        notify("Info", "No shortcuts found to delete.")
        return

    
    options = []
    for s in shortcuts:
     
        options.append(f"{s['name']}\0icon\x1f{s['icon']}") 


    
    display_options = [f"{s['name']}  🗑️" for s in shortcuts]
    
    selection = run_rofi("Delete Shortcut", items=display_options, lines=10)
    
    if selection:
       
        target = None
        for s in shortcuts:
            if f"{s['name']}  🗑️" == selection:
                target = s
                break
        
        if target:
            #confirm func
            confirm = run_rofi(f"Delete '{target['name']}'?", ["Yes, delete it", "No, cancel"], lines=2)
            if confirm == "Yes, delete it":
                try:
                  
                    os.remove(target['path'])
                    
                  
                    icon_p = Path(target['icon'])
                    if icon_p.exists() and ICON_DIR in icon_p.parents:
                      
                        os.remove(icon_p)
                        
                    subprocess.run(["update-desktop-database", str(APP_DIR)], check=False)
                    notify("Deleted", f"Removed '{target['name']}'")
                except Exception as e:
                    notify("Error", f"Failed to delete: {e}")

def main():
  
    mode = run_rofi("Web Shortcuts", ["➕ Create New Shortcut", "🗑️ Remove Existing Shortcut"], lines=2)
    
    if mode == "➕ Create New Shortcut":
        create_shortcut()
    elif mode == "🗑️ Remove Existing Shortcut":
        delete_shortcut()

if __name__ == "__main__":
    main()
