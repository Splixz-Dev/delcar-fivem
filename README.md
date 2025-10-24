SPLIXZ DEV -- DelCar

DelCar is a lightweight standalone FiveM script that lets players delete vehicles while aiming at them.  
It works on any server framework — ESX, QB, or custom — with no dependencies.

---

## 🔧 Features
- Toggle on/off with simple commands
- Deletes the aimed vehicle for **all players**, not just locally
- Fully **standalone** — no ESX/QB required
- Network-safe deletion (requests control before removing)
- Lightweight and performance-friendly
- Optional ACE permission support

---

## 💬 Commands
| Command | Description |
|----------|-------------|
| `/delcar` | Enable delete-on-aim mode |
| `/delcaroff` | Disable delete-on-aim mode |

While the mode is active:
- Pull out any weapon and aim at a vehicle.
- The vehicle despawns for everyone on the server.

---

## ⚙️ Optional ACE Permissions
If you want only admins to use it, open **server.lua** and set:
```lua
requireAce = true


---

## ⚙️ Installation
place the folder "delcar" in your servers resources directory.
Add the line below to your server.cfg
ensure delcar
Start the server and test with the above commands.