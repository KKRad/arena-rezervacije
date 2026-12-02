<?php
declare(strict_types=1);

/** Povezivanje korisničkog naloga s Telegramom (bot) i obrada dolaznog webhooka. */
final class Telegram
{
    public static function botUsername(): ?string
    {
        return Config::get('channels.telegram.username');
    }
    private static function webhookSecret(): ?string
    {
        return Config::get('channels.telegram.webhook_secret');
    }
    public static function enabled(): bool
    {
        return Notify::channel('telegram') !== null;
    }

    /** Kod za povezivanje (važi 30 min) — gost/osoblje ga šalje botu kroz t.me deep-link (/start <kod>). */
    public static function createLinkCode(int $userId): string
    {
        $code = bin2hex(random_bytes(12));
        Db::insert('telegram_link_codes', ['code' => $code, 'user_id' => $userId, 'created_utc' => Clock::nowUtc(), 'expires_utc' => Clock::utcPlus('+30 minutes')]);
        return $code;
    }

    public static function unlink(int $userId): void
    {
        Db::update('users', ['telegram_chat_id' => null], 'id = ?', [$userId]);
    }

    /** Provjera tajnog zaglavlja koje Telegram šalje uz svaki webhook poziv (postavljeno pri setWebhook). */
    public static function verifySecret(?string $header): bool
    {
        $s = self::webhookSecret();
        return $s !== null && $header !== null && hash_equals($s, $header);
    }

    /** Obrada jednog Telegram update-a (poruke). Tiho ignoriše sve osim /start <kod>. */
    public static function handleUpdate(array $update): void
    {
        $msg = $update['message'] ?? null;
        if (!$msg) return;
        $chatId = (int) ($msg['chat']['id'] ?? 0);
        $text = trim((string) ($msg['text'] ?? ''));
        if ($chatId === 0) return;
        $ch = Notify::channel('telegram');
        if (!$ch) return;

        if (preg_match('/^\/start\s+([a-f0-9]{24})$/', $text, $m)) {
            $row = Db::one('SELECT * FROM telegram_link_codes WHERE code = ? AND used_utc IS NULL AND expires_utc > ?', [$m[1], Clock::nowUtc()]);
            if (!$row) { try { $ch->send((string) $chatId, null, 'Kod za povezivanje je istekao ili je nevažeći. Zatražite novi iz aplikacije (Moj nalog).', null); } catch (Throwable) {} return; }
            Db::update('users', ['telegram_chat_id' => $chatId], 'id = ?', [$row['user_id']]);
            Db::update('telegram_link_codes', ['used_utc' => Clock::nowUtc()], 'id = ?', [$row['id']]);
            Audit::log('user.telegram_linked', 'user', $row['user_id']);
            try { $ch->send((string) $chatId, null, 'Arena Bakarni: Telegram je povezan. Ubuduće obavještenja o rezervacijama stižu ovdje.', null); } catch (Throwable) {}
            return;
        }
        if ($text === '/start') {
            try { $ch->send((string) $chatId, null, 'Zdravo! Da povežete nalog, otvorite „Moj nalog“ u aplikaciji Arena Bakarni i kliknite „Poveži Telegram“.', null); } catch (Throwable) {}
        }
    }
}
