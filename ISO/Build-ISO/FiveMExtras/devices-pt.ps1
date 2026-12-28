# Devices off, with the names they have in a Windows in Portuguese (extras.cmd calls it, only there). The same list as the
# English one of extras.cmd, with the names that Microsoft gives in machine.inf, msports.inf and pci.sys. The ones that
# have the same name in both languages (AMD PSP, AMD SMBus, Intel SMBus, PCI standard RAM Controller, Fax, Microsoft GS
# Wavetable Synth and Microsoft Kernel Debug Network Adapter) are already off by then.
$nomes = 'Timer de eventos de alta precisão', 'Timer do sistema', 'Controlador de interrupção programável', 'CMOS do sistema/relógio em tempo real',
    'Controlador de criptografia/descriptografia PCI', 'Controlador de Barramento SM', 'Controlador de Memória PCI',
    'Controlador de comunicação PCI simples', 'Controlador de aquisição de dados e processamento de sinal PCI', 'Porta de comunicação (COM1)',
    'Dispositivo do sistema básico', 'Dispositivo herdado', 'Processador de dados numéricos', 'Alto-falante do sistema'
foreach ($n in $nomes) { Start-Process -FilePath "$PSScriptRoot\DevManView.exe" -ArgumentList '/disable', "`"$n`"" -Wait -WindowStyle Hidden }
"Dispositivos (nomes em portugues): $($nomes.Count) nomes passados ao DevManView"
