import re
from dataclasses import replace, dataclass, asdict

@dataclass(frozen=True)
class Record:
    id: str
    title: str
    subtitle: str
    status: str
    value: int
    detail: str

    def json(self):
        return asdict(self)

def tokens(text: str) -> set[str]:
    return {part.strip().lower() for part in re.split(r"[,;\n]", text) if part.strip()}

def apply(record: Record, action: str, value: str) -> Record:
    if action == 'advance':
        stages = ['Assigned', 'In transit', 'Delivered']
        if record.status not in stages[:-1]:
            raise ValueError('Shipment is already delivered.')
        return replace(record, status=stages[stages.index(record.status) + 1])
    if action in {'match', 'evaluate'}:
        expected = tokens(record.detail)
        supplied = tokens(value)
        if not supplied or not expected:
            raise ValueError('Enter a comma-separated list.')
        score = len(expected & supplied) * 100 // len(expected)
        status = 'Matched' if action == 'match' else ('Passed' if score == 100 else 'Needs review')
        return replace(record, value=score, status=status)
    try:
        if not re.fullmatch(r'[+-]?[0-9]+', value.strip()):
            raise ValueError('Enter a whole number.')
        n = int(value)
    except ValueError:
        raise ValueError('Enter a whole number.') from None
    if action == 'stock':
        total = record.value + n
        if not -100000 <= n <= 100000 or not 0 <= total <= 100000:
            raise ValueError('Stock must remain between 0 and 100,000.')
        return replace(record, value=total, status='Low stock' if total < 15 else 'In stock')
    if action == 'check':
        if not 0 <= n <= 60000:
            raise ValueError('Latency must be between 0 and 60,000 ms.')
        return replace(record, value=n, status='Incident' if n > 500 else 'Healthy')
    if action == 'payment':
        if not 0 < n <= record.value:
            raise ValueError('Payment must be positive and no greater than the balance.')
        total = record.value - n
        return replace(record, value=total, status='Paid' if total == 0 else 'Due')
    raise ValueError('Unsupported action.')
