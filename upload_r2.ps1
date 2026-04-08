$novelSlug = "if-only-you-could-speak"
$sourceChapters = "stories\if_only_you_could_speak\content"
$destChapters = "novels\$novelSlug\chapters"
$destAssets = "novels\$novelSlug\assets"
$bucket = "web-novel-viewer-storage"

Write-Host "Creating directories..."
New-Item -ItemType Directory -Force -Path $destChapters | Out-Null
New-Item -ItemType Directory -Force -Path $destAssets | Out-Null

Write-Host "Copying cover art..."
Copy-Item "assets\cover_art.png" -Destination "$destAssets\cover_art.png" -Force

Write-Host "Formatting chapters..."
$files = Get-ChildItem "$sourceChapters\chapter-*.md"
foreach ($file in $files) {
    if ($file.Name -match "chapter-(\d+)\.md") {
        $num = [int]$matches[1]
        $newName = "{0:D5}.md" -f $num
        Copy-Item $file.FullName -Destination "$destChapters\$newName" -Force
    }
}

Write-Host "Uploading meta.json..."
wrangler r2 object put "$bucket/novels/$novelSlug/meta.json" --file="novels/$novelSlug/meta.json" --remote

Write-Host "Uploading chapters..."
$uploadFiles = Get-ChildItem "$destChapters\*.md"
foreach ($f in $uploadFiles) {
    wrangler r2 object put "$bucket/novels/$novelSlug/chapters/$($f.Name)" --file="$($f.FullName)" --remote
}

Write-Host "Uploading cover art..."
wrangler r2 object put "$bucket/novels/$novelSlug/assets/cover_art.png" --file="$destAssets\cover_art.png" --remote

Write-Host "Upload complete."