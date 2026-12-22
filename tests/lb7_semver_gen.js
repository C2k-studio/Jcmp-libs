// Cases for tests/semver_more_test.jex: the semver package of npm (version 7+) decides. Usage: node tests/lb7_semver_gen.js > tests/fixtures/semver_cases.txt
const s = require('/data/data/com.termux/files/usr/lib/node_modules/npm/node_modules/semver');
const versions = ['0.0.1','0.0.3','0.0.4','0.1.0','0.2.3','0.2.9','0.3.0','1.0.0','1.0.0-alpha','1.0.0-rc.1','1.2.3','1.2.3-beta.2','1.2.4','1.2.9','1.3.0','1.9.9','2.0.0','2.0.0-rc.1','2.0.1','2.1.0','3.0.0','10.20.30'];
const ranges = ['*','1.2.3','=1.2.3','>1.2.3','>=1.2.3','<1.2.3','<=1.2.3','^1.2.3','^0.2.3','^0.0.3','^0.0.0','^1.0.0','~1.2.3','~0.2.3','~1.0.0','1.2.x','1.x','1','0.2','>=1.0.0 <2.0.0','>= 1.0.0 < 2.0.0','>=1.2.3 <1.3.0','>1.0.0 <=2.0.0','^1.2.3 || ^3.0.0','<1.0.0 || >=2.0.0','1.2.3 || 1.2.4','^1.0.0-rc.1','>=1.0.0-alpha','^1.2.3-beta.2','~1.2.3-beta.2','>=2.0.0-rc.1 <2.0.0','x','>=1.2.3 ^1.0.0','>1 <3'];
for (const r of ranges) for (const v of versions) console.log(`sat;${v};${r};${s.satisfies(v, r) ? 1 : 0}`);
const incs = [['major','1.2.3'],['minor','1.2.3'],['patch','1.2.3'],['major','2.0.0-rc.1'],['minor','1.3.0-rc.1'],['patch','1.2.3-rc.1'],['major','1.2.3-rc.1'],['minor','1.2.3-rc.1'],['patch','0.0.0'],['major','0.9.9'],['minor','1.2.0-rc.1'],['major','1.0.0-rc.1']];
for (const [k, v] of incs) console.log(`inc;${k};${v};${s.inc(v, k)}`);
