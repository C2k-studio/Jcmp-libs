# Cases for tests/uuid_more_test.jex: Python uuid.uuid3 / uuid.uuid5 for 4 namespaces x 38 names. Usage: python3 -I tests/lb7_uuid_gen.py > tests/fixtures/uuid_named.txt
import uuid, random
rnd = random.Random(2)
ns = {'dns': uuid.NAMESPACE_DNS, 'url': uuid.NAMESPACE_URL, 'oid': uuid.NAMESPACE_OID, 'x500': uuid.NAMESPACE_X500}
names = ['example.org', 'python.org', '', 'a', 'hello world', 'สวัสดี', 'x' * 100, 'https://example.com/a?b=c'] + [''.join(rnd.choice('abcdefghij0123456789 /._-') for _ in range(rnd.randrange(1, 60))) for _ in range(30)]
for k, n in ns.items():
    for nm in names:
        print("named %s %s %s %s" % (k, nm.encode().hex() or '.', uuid.uuid3(n, nm), uuid.uuid5(n, nm)))
