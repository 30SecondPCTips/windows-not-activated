# Windows Not Activated? Find Out Why in 30 Seconds

Windows suddenly says **"Windows isn't activated"** after a motherboard change, an update or a reinstall? The troubleshooter gives an error code and no real answer?

This free tool checks how Windows is licensed on your PC and tells you, in plain English, **which situation you are in and what will actually fix it**.

It works on Windows 11 and Windows 10.

## What it can tell you

| Your situation | What the tool says |
| --- | --- |
| You replaced the motherboard or CPU | Whether Windows can find your digital license, and how to move it to the new hardware (or why it can't move) |
| Not activated after a reinstall | Whether you installed the wrong edition (Home instead of Pro, or the other way round) |
| Your PC came with Windows Home, but Pro is installed | That the license in your PC's firmware only activates Home, and your two options |
| Your PC has its own license, but Windows isn't using it | The two commands that load it |
| A business (volume / KMS) key is installed on a home PC | Why it will keep failing, and what to do |
| The product key was used on too many PCs | What the error means and your options |
| No internet, wrong date, or busy servers | That it's not a license problem at all |

## Safe by design

- **Read-only.** It changes nothing on your PC.
- **No administrator rights needed.**
- **Offline.** It sends nothing anywhere.
- **Never shows your full product key**, only the last 5 characters (the same as Windows shows).
- **It does not activate Windows.** No activators, no tricks. It tells you why activation fails and which official fix works.

## How to run it

1. Download [`Get-ActivationHelp.ps1`](https://github.com/30SecondPCTips/windows-not-activated/releases/latest/download/Get-ActivationHelp.ps1). One click: the file goes to your Downloads folder.
2. Open the Start menu, type **PowerShell** and open **Windows PowerShell**.
3. Paste this line and press Enter:

   ```powershell
   powershell -ExecutionPolicy Bypass -File "$env:USERPROFILE\Downloads\Get-ActivationHelp.ps1"
   ```

   `-ExecutionPolicy Bypass` only applies to this one run. It does not change your PC's settings.

## Example: after a motherboard change

```text
Windows activation help
-----------------------
Windows edition    : Windows Pro
Activated          : No
License type       : Digital license
Key ends with      : 3V66T (generic key, not your own)
Activation error   : 0xC004F211 - The hardware changed and no matching license was found
License in firmware: None found
Microsoft account  : No

Your situation
Windows cannot find a license for this PC's hardware.
No product key of your own is installed, so Windows looks for a digital license. It cannot
find one for this hardware. This usually happens after a motherboard change, or after
installing a different edition than before.

What to do
1. Check that you installed the same edition as before (Home or Pro). This PC has Windows Pro.
2. Sign in to Windows with the Microsoft account you used before, as an administrator.
3. Open Settings > System > Activation and select Troubleshoot. If it cannot fix it, choose
   'I changed hardware on this device recently', sign in, and pick this PC from the list.
4. If your PC is not in the list, or the troubleshooter cannot help, the license cannot move
   to this hardware. This is common for licenses that came with a PC (OEM) or from the old
   free Windows 7 or 8 upgrade. Then you need a product key for Windows Pro.
5. Note: this PC does not seem to use a Microsoft account. Without one, Windows cannot find
   a digital license linked to you.
```

## Changed hardware? What happens to your license

Windows links its activation to your PC's hardware, mostly the motherboard. What happens next depends on where your license came from.

| Where your license came from | New SSD, RAM or graphics card | New motherboard |
| --- | --- | --- |
| A Retail key you bought | Usually stays activated | Enter your key again. If it says the key was used too often, try phone activation: press Windows + R, type `slui 4` |
| A digital license linked to your Microsoft account | Usually stays activated | Settings > System > Activation > Troubleshoot > "I changed hardware on this device recently" |
| It came with the PC (OEM) | Usually stays activated | It does not move to a new motherboard |
| The old free upgrade from Windows 7 or 8 | Usually stays activated | Microsoft no longer lets these move to new hardware |

**Tip before you change hardware:** sign in to Windows with a Microsoft account first. That links your digital license to you, so you can move it later.

## Not activated after a reinstall

- Install the **same edition** you had before. A Pro license does not activate Home, and a Home license does not activate Pro.
- During setup, choose **"I don't have a product key"**. Windows activates by itself once you are online, if this PC has a digital license.
- If your PC came with Windows, its license is stored in the firmware. Windows setup normally picks the matching edition for you.

## Not activated after an update

Microsoft says some activation codes appear when its servers are busy after an upgrade. Wait a few hours, then open **Settings > System > Activation > Troubleshoot**.

If it still fails, run the tool. It tells you whether it's a real license problem.

## Activation error codes in plain English

Based on Microsoft's page [Get help with Windows activation errors](https://support.microsoft.com/en-us/windows/activation/get-help-with-windows-activation-errors). The tool shows the meaning of your code automatically.

| Error code | What it means | What usually fixes it |
| --- | --- | --- |
| 0xC004F211 | The hardware changed, and Windows found no license for the new hardware | See "Changed hardware?" above |
| 0xC004F213 | No product key was found on this PC | Same as 0xC004F211 |
| 0x803F7001 | No valid Windows license was found | Enter a valid 25-character key, or check the edition you installed |
| 0xC004F212, 0xC004F210, 0xC004E016, 0xC004F034 | The key is for a different edition or version | Use a key that matches your edition (Home or Pro), or install the matching edition |
| 0xC004F00F | A business (Enterprise) key is used on Home or Pro | Use a key that matches your edition |
| 0xC004C003 | The key is blocked because it was used on too many PCs | Ask the seller for a working key, or check for an original key from your PC maker |
| 0xC004C008, 0xC004C770, 0x803FA071 | The key was used on too many PCs | One key per PC. After a hardware change, try phone activation (`slui 4`) |
| 0xC004C020 | A volume (business) license was used on too many PCs | Contact the organization that gave you the key |
| 0x8007232B, 0xC004F074, 0xC004F038, 0x8007007B | A business (KMS) key can't reach its organization's server | On a work PC, connect to the work network. On a home PC, use a Retail key |
| 0xC004C060, 0x803FA067, 0xC004F050 | The key can't be used, or servers were busy after an upgrade | Wait, then select Activate again. If it keeps failing, use a different key |
| 0xC004FC03, 0x8007267C | No internet, or a firewall is blocking activation | Check your connection and firewall |
| 0x80072F8F | Wrong date or time, or the activation service can't be reached | Fix the date and time, then restart |
| 0xC004E028 | Windows is already trying to activate | Wait for it to finish |
| 0xD0000272, 0xC0000272, 0xC004C012, 0xC004C013, 0xC004C014 | Microsoft's activation server is temporarily down | Nothing. Windows activates by itself when it's back |
| 0x87E10BC6 | Activation server or licensing service error | Wait a few minutes, then run the troubleshooter |
| 0x803FABBA | Not on Microsoft's list. It has been reported after a big Windows update on PCs whose license came from an older Windows version | Run the tool to see which case you are in |

## Questions

**Will this activate Windows for me?**
No. It only tells you why Windows isn't activated and which official fix works for your case.

**Does it work on Windows 10?**
Yes, on Windows 10 and Windows 11.

**Is my product key sent anywhere?**
No. The tool works offline and never reads your full key.

**The tool says I need a new key. Which kind should I get?**
A Retail key for the same edition you have installed (Home or Pro). Retail keys can move to a new PC later. See the guide below.

## Use it in your own scripts

```powershell
$info = & .\Get-ActivationHelp.ps1 -AsObject
$info.Situation   # one-line answer
$info.WhatToDo    # the steps, as a list
```

## Learn more

- Check your license type: [windows-license-check](https://github.com/30SecondPCTips/windows-license-check) shows whether your license is Retail, OEM or Volume
- Windows 11 generic keys explained: [what they do, and why they don't activate Windows](https://gist.github.com/30SecondPCTips/f3f4f763cf7efc15c196555690630e19)
- Full guide: [OEM vs Retail Windows Keys: what's the difference and how to check yours](https://kbkeys.com/oem-vs-retail-windows-keys/)
- Watch: [OEM or Retail Windows key? Know this before you pay](https://www.youtube.com/shorts/OnktGw5Gk5Q) (30-second video)
- More short tips: [30 Second PC Tips on YouTube](https://www.youtube.com/@30SecondPCTips)

30 Second PC Tips is made by [KBKeys](https://kbkeys.com), an online store that sells Windows and Office keys.

## License

[MIT](LICENSE). Use it, change it and share it freely.

Microsoft and Windows are trademarks of Microsoft. This project is not affiliated with or endorsed by Microsoft.
