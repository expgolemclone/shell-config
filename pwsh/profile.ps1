if ($IsWindows) {
    $utf8NoBom = [System.Text.UTF8Encoding]::new($false)
    [Console]::InputEncoding = $utf8NoBom
    [Console]::OutputEncoding = $utf8NoBom
    $OutputEncoding = $utf8NoBom
}

function l {
    Clear-Host
    Get-ChildItem @args
}

function u {
    if ($MyInvocation.ExpectingInput) {
        $input | uv run python @args
    } else {
        uv run python @args
    }
}

Set-Alias -Name a -Value agy
Set-Alias -Name c -Value Clear-Host
Set-Alias -Name n -Value nvim
Set-Alias -Name p -Value pi

$readableWhite = $PSStyle.Foreground.White

$PSStyle.FileInfo.Directory = $readableWhite
$PSStyle.FileInfo.SymbolicLink = $readableWhite

foreach ($extension in @('.zip', '.tgz', '.gz', '.tar', '.nupkg', '.cab', '.7z')) {
    $PSStyle.FileInfo.Extension.Remove($extension)
}

if (Get-Module -ListAvailable -Name PSReadLine) {
    Set-PSReadLineOption -Colors @{
        String  = "White"
        Comment = "`e[36m"
    }

    if ($env:WT_SESSION) {
        Set-PSReadLineKeyHandler -Chord Ctrl+c -Function CancelLine
        Remove-PSReadLineKeyHandler -Chord Ctrl+v
    }
}

Remove-Variable -Scope Global -Name __mise_pwsh_previous_prompt_function -ErrorAction SilentlyContinue
function global:prompt {
    $loc = $ExecutionContext.SessionState.Path.CurrentLocation
    if ($loc.Provider.Name -eq 'FileSystem') {
        $Host.UI.RawUI.WindowTitle = $loc.ProviderPath
        if ($env:TERM_PROGRAM -eq 'WezTerm') {
            $uri = [uri]::new($loc.ProviderPath, [UriKind]::Absolute)
            [Console]::Write("`e]7;$($uri.AbsoluteUri)`e\")
        }
        if ($env:WT_SESSION) {
            return "$([char]27)]9;9;`"$($loc.ProviderPath)`"$([char]27)\PS $loc$('>' * ($nestedPromptLevel + 1)) "
        }
    } else {
        $Host.UI.RawUI.WindowTitle = $loc.Path
    }
    "PS $loc$('>' * ($nestedPromptLevel + 1)) "
}

(& mise activate pwsh) | Out-String | Invoke-Expression
