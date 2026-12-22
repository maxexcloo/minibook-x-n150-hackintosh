// Brightness keys: the EC reports them through Intel HID (HIDD.HPEM), which
// macOS has no driver for. Requires the _Q05 -> XQ05 and _Q06 -> XQ06 renames.
DefinitionBlock ("", "SSDT", 2, "MBXN", "BRTKEYS", 0x00000000)
{
    External (_SB_.PC00.LPCB.H_EC, DeviceObj)
    External (_SB_.PC00.LPCB.H_EC.XQ05, MethodObj)
    External (_SB_.PC00.LPCB.H_EC.XQ06, MethodObj)
    External (_SB_.PC00.PS2K, DeviceObj)

    Scope (_SB.PC00.LPCB.H_EC)
    {
        Method (_Q05, 0, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                Notify (\_SB.PC00.PS2K, 0x0405) // Brightness down (_Q05 is the down key)
            }
            Else
            {
                XQ05 ()
            }
        }

        Method (_Q06, 0, NotSerialized)
        {
            If (_OSI ("Darwin"))
            {
                Notify (\_SB.PC00.PS2K, 0x0406) // Brightness up
            }
            Else
            {
                XQ06 ()
            }
        }
    }
}
