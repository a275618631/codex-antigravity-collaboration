"""Public-source ledger helpers. The caller owns network access."""
from datetime import datetime
from hashlib import sha256
from urllib.parse import urlsplit


def timestamp(value):
    dt = datetime.fromisoformat(value.replace("Z", "+00:00"))
    if dt.tzinfo is None:
        raise ValueError("timezone required")
    return dt


def record(url, retrieved_at, scope, cursor, parser_version, expires_at, status,
           content="", etag=None, published_at=None, coverage=None, excerpt="",
           error=None, recheck_rule="task expiry"):
    parts = urlsplit(url)
    if (parts.scheme not in ("http", "https") or not parts.hostname
            or parts.username or parts.password or parts.query or parts.fragment):
        raise ValueError("use a public URL without credentials, query or fragment")
    if status not in ("ok", "empty", "not_modified", "forbidden", "timeout", "truncated", "error"):
        raise ValueError("invalid status")
    if timestamp(expires_at) < timestamp(retrieved_at):
        raise ValueError("invalid expiry")
    return dict(url=url, retrieved_at=retrieved_at, published_at=published_at,
                scope=scope, cursor=cursor, parser_version=parser_version,
                expires_at=expires_at, status=status, etag=etag,
                hash=sha256(content.encode()).hexdigest() if status in ("ok", "empty") else None,
                coverage=coverage or [], excerpt=excerpt[:500], error=error,
                recheck_rule=recheck_rule)


def plan(urls, entries, scope, parser_version, now, live=False):
    """Return cursors needing a fetch. Callers set ok/empty only after verifying complete cursor coverage; a partial result is truncated and never counts as coverage."""
    current = timestamp(now)
    latest = {}
    for entry in entries:
        if entry["scope"] != scope or entry["parser_version"] != parser_version:
            continue
        key = (entry["url"], entry["cursor"])
        if key not in latest or timestamp(entry["retrieved_at"]) >= timestamp(latest[key]["retrieved_at"]):
            latest[key] = entry
    needed = []
    for url, cursor in urls:
        entry = latest.get((url, cursor))
        if live or not entry or entry["status"] not in ("ok", "empty") or timestamp(entry["expires_at"]) <= current:
            needed.append((url, cursor))
    return needed


def unchanged(previous, response):
    """Resolve HTTP 304 only against matching successful evidence."""
    if (not previous or previous["status"] not in ("ok", "empty")
            or response["status"] != "not_modified"
            or any(previous[k] != response[k] for k in ("url", "cursor", "scope", "parser_version"))):
        raise ValueError("304 without matching successful evidence")
    return dict(response, status=previous["status"], hash=previous["hash"],
                excerpt=previous["excerpt"], coverage=previous["coverage"],
                etag=response["etag"] or previous["etag"])
