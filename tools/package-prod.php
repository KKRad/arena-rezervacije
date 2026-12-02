<?php
// Pravi build/prod/ za produkcionu poddomenu (kod u korijenu poddomene, zaštićen .htaccess-om),
// po istom obrascu kao tools/package-proba.php, ali env=prod (bez prikaza kodova za provjeru,
// ograničenje pokušaja prijave uvijek aktivno) i sa MySQL bazom.
// php tools/package-prod.php <db_name> <db_user> --domain=rezervacije.brckoworldcup.com
// Lozinka baze se čita iz storage/prod-db-pass (nije u gitu). Email (SMTP) iz storage/prod-smtp.json ako postoji.
$root = dirname(__DIR__);
$opts = ['domain' => 'rezervacije.brckoworldcup.com']; $pos = [];
foreach (array_slice($argv, 1) as $a) {
    if (preg_match('/^--domain=(.+)$/', $a, $m)) $opts['domain'] = $m[1];
    else $pos[] = $a;
}
[$dbName, $dbUser] = $pos + [null, null];
$pass = trim((string) @file_get_contents("$root/storage/prod-db-pass"));
if (!$dbName || !$dbUser || $pass === '') exit("Upotreba: php tools/package-prod.php <db_name> <db_user> (traži storage/prod-db-pass)\n");
$out = "$root/build/prod";
exec('rm -rf ' . escapeshellarg($out));
mkdir("$out/storage/backup", 0775, true); mkdir("$out/storage/pdf", 0775, true);
$copy = function (string $src, string $dst) use (&$copy) {
    if (is_dir($src)) { @mkdir($dst, 0775, true); foreach (scandir($src) as $f) if ($f[0] !== '.') $copy("$src/$f", "$dst/$f"); }
    else copy($src, $dst);
};
foreach (['app', 'migrations'] as $d) $copy("$root/$d", "$out/$d");
$copy("$root/public/_rs", "$out/_rs");
copy("$root/public/_rs/sw.js", "$out/sw.js"); // na korijenu da obuhvati cijeli sajt (opseg service workera = njegova putanja)
@mkdir("$out/tools"); foreach (['backup-lib.php', 'restore-check.php', 'migrate.php'] as $f) copy("$root/tools/$f", "$out/tools/$f");
copy("$root/cron.php", "$out/cron.php");
@mkdir("$out/assets/img", 0775, true);
foreach (['logo-light.webp', 'favicon.png'] as $f) copy("$root/../arena-bakarni-site/assets/img/$f", "$out/assets/img/$f");
$dbExport = var_export(['dsn' => "mysql:host=127.0.0.1;port=3306;dbname=$dbName;charset=utf8mb4", 'user' => $dbUser, 'pass' => $pass], true);
$smtpFile = "$root/storage/prod-smtp.json";
$channels = is_file($smtpFile) ? ['email' => json_decode((string) file_get_contents($smtpFile), true)] : [];
$tgFile = "$root/storage/prod-telegram.json";
if (is_file($tgFile)) $channels['telegram'] = json_decode((string) file_get_contents($tgFile), true);
$channelsExport = var_export($channels, true);
file_put_contents("$out/config.php", "<?php\n// PRODUKCIJA — stvarni podaci, stvarni gosti.\nreturn ['env' => 'prod', 'auto_setup' => false, 'show_dev_codes' => false,\n  'db' => $dbExport,\n  'data_dir' => dirname(__DIR__) . '/storage',\n  'base_url' => 'https://{$opts['domain']}', 'cookie_secure' => true, 'registration_enabled' => true,\n  'channels' => $channelsExport,\n];\n");
$htDeny = "Require all denied\n";
foreach (['app', 'migrations', 'tools', 'storage'] as $d) file_put_contents("$out/$d/.htaccess", $htDeny);
file_put_contents("$out/.htaccess", <<<HT
Options -Indexes
DirectoryIndex disabled
<FilesMatch "^(config\.php|cron\.php|.*\.md|.*\.sql|.*\.lock|.*\.json|.*\.sqlite.*)\$">
  Require all denied
</FilesMatch>
<IfModule mod_rewrite.c>
  RewriteEngine On
  RewriteRule ^(app|migrations|tools|storage)(/|\$) - [F,L]
  RewriteRule ^\$ /rezervacije/ [R=302,L]
  RewriteRule ^(rezervacije|nalog|administracija)(/.*)?\$ _rs/index.php [L,QSA]
</IfModule>
HT);
file_put_contents("$out/robots.txt", "User-agent: *\nAllow: /\n");
function prod_archive(string $root, string $out): void {
    $hash = trim((string) shell_exec('git -C ' . escapeshellarg($root) . ' rev-parse --short HEAD 2>/dev/null')) ?: 'nogit';
    @mkdir("$root/build/archive", 0775, true);
    $zipPath = "$root/build/archive/prod-" . date('Ymd-His') . "-$hash.zip";
    $z = new ZipArchive(); $z->open($zipPath, ZipArchive::CREATE);
    $it = new RecursiveIteratorIterator(new RecursiveDirectoryIterator($out, FilesystemIterator::SKIP_DOTS));
    foreach ($it as $f) $z->addFile($f->getPathname(), substr($f->getPathname(), strlen($out) + 1));
    $z->close();
    echo "arhiva za vraćanje: build/archive/" . basename($zipPath) . "\n";
}
echo "build/prod spreman (domena: {$opts['domain']}" . (is_file($smtpFile) ? ', email povezan' : ', BEZ emaila — registracija ostaje zatvorena dok se ne poveže') . ")\n";
prod_archive($root, $out);
