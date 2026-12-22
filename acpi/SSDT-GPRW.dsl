// Instant wake: devices sharing wake GPE 0x6D (XHCI, HDAS, CNVW, XDCI) wake the
// machine seconds after it sleeps. Drop their wake capability on macOS.
// Requires the GPRW -> XPRW rename.
DefinitionBlock ("", "SSDT", 2, "MBXN", "GPRW", 0x00000000)
{
    External (XPRW, MethodObj)

    Method (GPRW, 2, NotSerialized)
    {
        If ((_OSI ("Darwin") && (Arg0 == 0x6D)))
        {
            Return (Package (0x02)
            {
                0x6D,
                Zero
            })
        }

        Return (XPRW (Arg0, Arg1))
    }
}
