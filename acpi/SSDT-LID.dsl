// Lid: _LID reads the lid bit through ECRD (RefOf), which fails in macOS's ACPI
// interpreter, so the lid never reports closed. Requires the _LID -> XLID rename.
DefinitionBlock ("", "SSDT", 2, "MBXN", "LID", 0x00000000)
{
    External (_SB_.PC00.LPCB.H_EC.LID0, DeviceObj)
    External (_SB_.PC00.LPCB.H_EC.LID0.XLID, MethodObj)
    External (_SB_.PC00.LPCB.H_EC.LSTE, FieldUnitObj)

    Scope (_SB.PC00.LPCB.H_EC.LID0)
    {
        Method (_LID, 0, Serialized)
        {
            If (_OSI ("Darwin"))
            {
                Return (\_SB.PC00.LPCB.H_EC.LSTE)
            }

            Return (XLID ())
        }
    }
}
