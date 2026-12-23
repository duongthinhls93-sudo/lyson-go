// Giúp app mở và nghe thuyết minh được khi mất mạng.
// Bộ lưu sẵn của Flutter tính sai đường dẫn khi app nằm trong thư mục con
// (/lyson-go/) nên không dùng được, file này thay cho nó.
//
// Mỗi file được lưu kèm mã nội dung: ra bản mới chỉ tải lại file đã đổi.
// tools/offline_files.js điền danh sách sau mỗi lần build: {đường dẫn: [mã, số byte, thuộc khung app]}
const FILES = {"assets/AssetManifest.bin":["e6306beb3e103c4c",27531,1],"assets/AssetManifest.bin.json":["48c513149f656de6",36710,1],"assets/AssetManifest.json":["0b6336f0a2d2ed15",25085,1],"assets/FontManifest.json":["465e7f6a1be231d0",1652,1],"assets/assets/audio/sight_chuahang_english.mp3":["583e325c7438d764",380589,0],"assets/assets/audio/sight_chuahang_female.mp3":["87f41b0c818e6a34",391725,0],"assets/assets/audio/sight_chuahang_male.mp3":["925ad7915e4e953d",360285,0],"assets/assets/audio/sight_daobe_english.mp3":["a41e2b567100c937",290349,0],"assets/assets/audio/sight_daobe_female.mp3":["bbbbf4edc5bb6ad8",364365,0],"assets/assets/audio/sight_daobe_male.mp3":["9aab24a2fe43fd19",330525,0],"assets/assets/audio/sight_thoiloi_english.mp3":["d9423f3e8fe32134",346605,0],"assets/assets/audio/sight_thoiloi_female.mp3":["1fab2b71cd1660a0",362205,0],"assets/assets/audio/sight_thoiloi_male.mp3":["626df434d4d864e8",330765,0],"assets/assets/audio/sight_toi_english.mp3":["ef2f3fdb442efc60",403629,0],"assets/assets/audio/sight_toi_female.mp3":["ad33797ff945908f",409485,0],"assets/assets/audio/sight_toi_male.mp3":["922a5ada76a2901a",362925,0],"assets/assets/audio/sight_tovo_english.mp3":["ce47dcbc677043e9",424557,0],"assets/assets/audio/sight_tovo_female.mp3":["747e9bc923e3e023",427725,0],"assets/assets/audio/sight_tovo_male.mp3":["89cc72ec83144961",393645,0],"assets/assets/audio/story_hanhtoi_english.mp3":["9132a06dd9b03c5c",500205,0],"assets/assets/audio/story_hanhtoi_female.mp3":["f4117b9fbb02943a",506685,0],"assets/assets/audio/story_hanhtoi_male.mp3":["231ff1d03b80ee2c",454125,0],"assets/assets/audio/story_hoangsa_english.mp3":["87c4e5d695211945",688749,0],"assets/assets/audio/story_hoangsa_female.mp3":["b19d360207e348a0",655245,0],"assets/assets/audio/story_hoangsa_male.mp3":["c6dde59b8492e569",584685,0],"assets/assets/audio/story_nuilua_english.mp3":["87cdfa9acceca8c1",486573,0],"assets/assets/audio/story_nuilua_female.mp3":["494e34491e6451b5",488925,0],"assets/assets/audio/story_nuilua_male.mp3":["dac50b6dd345684c",441885,0],"assets/assets/brand/google_g.png":["f06d6095821ca66e",3457,0],"assets/assets/brand/logo.webp":["1feb6ceccee6a2af",28018,0],"assets/assets/data/ferries.json":["1350b8d49469dca2",4520,1],"assets/assets/fonts/BeVietnamPro-Bold.ttf":["aef76cd15b8c9faa",126228,1],"assets/assets/fonts/BeVietnamPro-Medium.ttf":["557a1c42a7f8eb83",122644,1],"assets/assets/fonts/BeVietnamPro-Regular.ttf":["4ad53eac036092be",120228,1],"assets/assets/fonts/BeVietnamPro-SemiBold.ttf":["cbf437bf71c8536a",123064,1],"assets/assets/fonts/LySonSerif-Bold.ttf":["ac4cca7f3521d937",49476,1],"assets/assets/images/e1.webp":["20256fa955895596",8120,0],"assets/assets/images/e2.webp":["0dcbd46c2c4295a0",7210,0],"assets/assets/images/h1.webp":["1c627381c6bc9ec6",8722,0],"assets/assets/images/h2.webp":["f69a0cc4f554b051",6482,0],"assets/assets/images/sights/chuahang_1.webp":["048f600eb2388904",143844,0],"assets/assets/images/sights/chuahang_2.webp":["390f483fc1939d10",177814,0],"assets/assets/images/sights/chuahang_3.webp":["f67768662d99d3c8",107496,0],"assets/assets/images/sights/chuahang_thumb.webp":["d6eb1ea6a7822331",27922,0],"assets/assets/images/sights/daobe_1.webp":["baec4b5ab3ae6cc4",104808,0],"assets/assets/images/sights/daobe_2.webp":["00ce9cb0ac1440cf",80300,0],"assets/assets/images/sights/daobe_thumb.webp":["2bc4f64cc78f8f24",23262,0],"assets/assets/images/sights/thoiloi_1.webp":["4f77fb3e8985365e",40252,0],"assets/assets/images/sights/thoiloi_thumb.webp":["baf495208fd54ffd",9410,0],"assets/assets/images/sights/toi_1.webp":["6ed75f3386f5c594",90112,0],"assets/assets/images/sights/toi_2.webp":["173625cfb627430d",123472,0],"assets/assets/images/sights/toi_3.webp":["ad4517b63613efa3",99700,0],"assets/assets/images/sights/toi_thumb.webp":["357e7650bd311011",21250,0],"assets/assets/images/sights/tovo_1.webp":["5b20379426141a41",81216,0],"assets/assets/images/sights/tovo_thumb.webp":["8435de65c2243471",16782,0],"assets/assets/images/t1.webp":["2c45a2481a7ade02",6732,0],"assets/assets/images/v1.webp":["8feafc1677a77bf5",7674,0],"assets/assets/images/v2.webp":["417b1679f0333910",8470,0],"assets/assets/images/v3.webp":["0e15a21a84c8a714",9064,0],"assets/assets/tiles/12/3288/1870.png":["0bb250c0fc76d415",547,0],"assets/assets/tiles/12/3288/1871.png":["26745cc15fb51403",940,0],"assets/assets/tiles/12/3289/1870.png":["2c607db2690306c8",10015,0],"assets/assets/tiles/12/3289/1871.png":["d6e81c963a8922c8",907,0],"assets/assets/tiles/13/6577/3740.png":["71d255be7a19736d",103,0],"assets/assets/tiles/13/6577/3741.png":["71d255be7a19736d",103,0],"assets/assets/tiles/13/6577/3742.png":["5d4dd8b80213eac8",628,0],"assets/assets/tiles/13/6578/3740.png":["a9ea5c3abffddcc9",3057,0],"assets/assets/tiles/13/6578/3741.png":["e986cac2c733e74e",13411,0],"assets/assets/tiles/13/6578/3742.png":["b631a16388be1068",1415,0],"assets/assets/tiles/13/6579/3741.png":["7c2ccf040dcdd107",13448,0],"assets/assets/tiles/13/6579/3742.png":["b27db9d582a0541f",802,0],"assets/assets/tiles/14/13155/7480.png":["71d255be7a19736d",103,0],"assets/assets/tiles/14/13155/7481.png":["71d255be7a19736d",103,0],"assets/assets/tiles/14/13155/7482.png":["71d255be7a19736d",103,0],"assets/assets/tiles/14/13155/7483.png":["71d255be7a19736d",103,0],"assets/assets/tiles/14/13155/7484.png":["71d255be7a19736d",103,0],"assets/assets/tiles/14/13156/7480.png":["23a3df21664eee66",896,0],"assets/assets/tiles/14/13156/7481.png":["60a120333bb47258",5719,0],"assets/assets/tiles/14/13156/7482.png":["dcd7330f90ce58ca",1875,0],"assets/assets/tiles/14/13156/7483.png":["f2de3ac6e5c8557b",8012,0],"assets/assets/tiles/14/13156/7484.png":["f724a66de7ed2659",675,0],"assets/assets/tiles/14/13157/7482.png":["4489d1a8e2023459",4631,0],"assets/assets/tiles/14/13157/7483.png":["d31d4be850361aed",23448,0],"assets/assets/tiles/14/13157/7484.png":["689d66761292556c",1031,0],"assets/assets/tiles/14/13158/7482.png":["110b5baae1fb7339",5275,0],"assets/assets/tiles/14/13158/7483.png":["28790fdb98cfcd34",21561,0],"assets/assets/tiles/14/13158/7484.png":["5fac8ebc336c249c",1061,0],"assets/assets/tiles/14/13159/7482.png":["f4017f43db0207e3",618,0],"assets/assets/tiles/14/13159/7483.png":["7ef9e188cf757bcc",14687,0],"assets/assets/tiles/14/13159/7484.png":["74af1df557c18a9a",1279,0],"assets/assets/tiles/15/26311/14961.png":["71d255be7a19736d",103,0],"assets/assets/tiles/15/26311/14962.png":["1c77b348765c6629",103,0],"assets/assets/tiles/15/26311/14963.png":["71d255be7a19736d",103,0],"assets/assets/tiles/15/26311/14964.png":["1c77b348765c6629",103,0],"assets/assets/tiles/15/26311/14965.png":["71d255be7a19736d",103,0],"assets/assets/tiles/15/26311/14966.png":["1c77b348765c6629",103,0],"assets/assets/tiles/15/26311/14967.png":["71d255be7a19736d",103,0],"assets/assets/tiles/15/26311/14968.png":["1c77b348765c6629",103,0],"assets/assets/tiles/15/26311/14969.png":["1c77b348765c6629",103,0],"assets/assets/tiles/15/26312/14961.png":["fe27b2495b0dce4d",1159,0],"assets/assets/tiles/15/26312/14962.png":["ecf30bc3340f6ebc",8463,0],"assets/assets/tiles/15/26312/14963.png":["31692c6380d1e58a",801,0],"assets/assets/tiles/15/26312/14964.png":["1a6fa2a97ca48cfd",692,0],"assets/assets/tiles/15/26312/14965.png":["2790588011ca0d28",1350,0],"assets/assets/tiles/15/26312/14966.png":["844d21add24f8f4d",4786,0],"assets/assets/tiles/15/26312/14967.png":["71d255be7a19736d",103,0],"assets/assets/tiles/15/26312/14968.png":["1c77b348765c6629",103,0],"assets/assets/tiles/15/26312/14969.png":["1c77b348765c6629",103,0],"assets/assets/tiles/15/26313/14961.png":["9f3a9c0bbd4e9d90",833,0],"assets/assets/tiles/15/26313/14962.png":["ebc3c75c6f3692f9",3497,0],"assets/assets/tiles/15/26313/14963.png":["71d255be7a19736d",103,0],"assets/assets/tiles/15/26313/14964.png":["71d255be7a19736d",103,0],"assets/assets/tiles/15/26313/14965.png":["12d2f0143e1c943f",1895,0],"assets/assets/tiles/15/26313/14966.png":["ae29d1d41aeb0075",22705,0],"assets/assets/tiles/15/26313/14967.png":["bd298a38feb5ced4",822,0],"assets/assets/tiles/15/26313/14968.png":["1c77b348765c6629",103,0],"assets/assets/tiles/15/26313/14969.png":["ba444df6b3baab5d",1159,0],"assets/assets/tiles/15/26314/14964.png":["71d255be7a19736d",103,0],"assets/assets/tiles/15/26314/14965.png":["decd56d8618c97c3",5224,0],"assets/assets/tiles/15/26314/14966.png":["318c3e11ee93a95a",23125,0],"assets/assets/tiles/15/26314/14967.png":["c847866121f6fe4b",20808,0],"assets/assets/tiles/15/26314/14968.png":["78131d13568b6a99",636,0],"assets/assets/tiles/15/26314/14969.png":["a5155f0c9f30908e",612,0],"assets/assets/tiles/15/26315/14964.png":["71d255be7a19736d",103,0],"assets/assets/tiles/15/26315/14965.png":["3a81459b70d9e8cc",11449,0],"assets/assets/tiles/15/26315/14966.png":["9dd5cfebf836f2ac",14746,0],"assets/assets/tiles/15/26315/14967.png":["30342212d65c0ffe",23280,0],"assets/assets/tiles/15/26315/14968.png":["a745f8a08648c443",1132,0],"assets/assets/tiles/15/26315/14969.png":["1c77b348765c6629",103,0],"assets/assets/tiles/15/26316/14964.png":["71d255be7a19736d",103,0],"assets/assets/tiles/15/26316/14965.png":["2c17a514b81f0cf8",10995,0],"assets/assets/tiles/15/26316/14966.png":["73a0e20b51462db6",12361,0],"assets/assets/tiles/15/26316/14967.png":["8fecd78e2db68929",23616,0],"assets/assets/tiles/15/26316/14968.png":["1bb2738b17ebc835",2587,0],"assets/assets/tiles/15/26316/14969.png":["1c77b348765c6629",103,0],"assets/assets/tiles/15/26317/14964.png":["71d255be7a19736d",103,0],"assets/assets/tiles/15/26317/14965.png":["921d0433688a054e",6408,0],"assets/assets/tiles/15/26317/14966.png":["ac59d8ec69f68d03",16121,0],"assets/assets/tiles/15/26317/14967.png":["9d9270c132cc073a",18157,0],"assets/assets/tiles/15/26317/14968.png":["1c77b348765c6629",103,0],"assets/assets/tiles/15/26317/14969.png":["1c77b348765c6629",103,0],"assets/assets/tiles/15/26318/14964.png":["71d255be7a19736d",103,0],"assets/assets/tiles/15/26318/14965.png":["80031bf182dd247b",1381,0],"assets/assets/tiles/15/26318/14966.png":["456a42d4afcbdf66",21893,0],"assets/assets/tiles/15/26318/14967.png":["62f9c8cfed202d31",18160,0],"assets/assets/tiles/15/26318/14968.png":["4537439b430c5d90",2865,0],"assets/assets/tiles/15/26318/14969.png":["1c77b348765c6629",103,0],"assets/assets/tiles/16/52622/29928.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52622/29929.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52622/29930.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52622/29931.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52622/29932.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52622/29933.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52622/29934.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52622/29935.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52622/29936.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52622/29937.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52622/29938.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52623/29923.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52623/29924.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52623/29925.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52623/29926.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52623/29928.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52623/29929.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52623/29930.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52623/29931.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52623/29932.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52623/29933.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52623/29934.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52623/29935.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52623/29936.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52623/29937.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52623/29938.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52624/29923.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52624/29924.png":["ce06c62329616f11",2463,0],"assets/assets/tiles/16/52624/29925.png":["f7cdb60d65871b16",637,0],"assets/assets/tiles/16/52624/29926.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52624/29928.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52624/29929.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52624/29930.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52624/29931.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52624/29932.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52624/29933.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52624/29934.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52624/29935.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52624/29936.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52624/29937.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52624/29938.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52625/29923.png":["8dbf06eaee35cc41",1408,0],"assets/assets/tiles/16/52625/29924.png":["0e9899eea10734da",11589,0],"assets/assets/tiles/16/52625/29925.png":["e5810c1801bded66",5231,0],"assets/assets/tiles/16/52625/29926.png":["87069551642c4624",722,0],"assets/assets/tiles/16/52625/29928.png":["1e1b9d5c38554cc5",738,0],"assets/assets/tiles/16/52625/29929.png":["7e999ebe623999cc",854,0],"assets/assets/tiles/16/52625/29930.png":["a7f18d4bdc992ef7",872,0],"assets/assets/tiles/16/52625/29931.png":["97555931370bccb9",1567,0],"assets/assets/tiles/16/52625/29932.png":["7188af43c9dd886d",13921,0],"assets/assets/tiles/16/52625/29933.png":["650e5db5de51c490",3036,0],"assets/assets/tiles/16/52625/29934.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52625/29935.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52625/29936.png":["1c77b348765c6629",103,0],"assets/assets/tiles/16/52625/29937.png":["1c77b348765c6629",103,0],"assets/assets/tiles/16/52625/29938.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52626/29923.png":["ea34e8570f4022a3",1046,0],"assets/assets/tiles/16/52626/29924.png":["7d63ce08c15cf91e",6955,0],"assets/assets/tiles/16/52626/29925.png":["a68c0739154d8ab5",1313,0],"assets/assets/tiles/16/52626/29926.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52626/29928.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52626/29929.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52626/29930.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52626/29931.png":["f56c8dda2b4be321",3719,0],"assets/assets/tiles/16/52626/29932.png":["2f037f06ed36dc02",21349,0],"assets/assets/tiles/16/52626/29933.png":["6d836314916f8153",22535,0],"assets/assets/tiles/16/52626/29934.png":["7aa9362598d881fb",709,0],"assets/assets/tiles/16/52626/29935.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52626/29936.png":["1c77b348765c6629",103,0],"assets/assets/tiles/16/52626/29937.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52626/29938.png":["1c77b348765c6629",103,0],"assets/assets/tiles/16/52627/29923.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52627/29924.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52627/29925.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52627/29926.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52627/29928.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52627/29929.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52627/29930.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52627/29931.png":["64d2a38aadce93d8",2658,0],"assets/assets/tiles/16/52627/29932.png":["37c755ad23ec1607",20525,0],"assets/assets/tiles/16/52627/29933.png":["d3d4739dac6f2e4d",15383,0],"assets/assets/tiles/16/52627/29934.png":["6809a7c75d756cf0",1488,0],"assets/assets/tiles/16/52627/29935.png":["d5a2f1a1b6b75639",629,0],"assets/assets/tiles/16/52627/29936.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52627/29937.png":["1c77b348765c6629",103,0],"assets/assets/tiles/16/52627/29938.png":["841c2b860487ea1b",576,0],"assets/assets/tiles/16/52628/29928.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52628/29929.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52628/29930.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52628/29931.png":["6744f4dc52a76589",5399,0],"assets/assets/tiles/16/52628/29932.png":["dea337c685ab7f25",18832,0],"assets/assets/tiles/16/52628/29933.png":["464a6ac095e51b27",34094,0],"assets/assets/tiles/16/52628/29934.png":["d39f7c5337f44ddc",25722,0],"assets/assets/tiles/16/52628/29935.png":["6a1de0296cb983cf",9124,0],"assets/assets/tiles/16/52628/29936.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52628/29937.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52628/29938.png":["52db434d7f7f0140",1355,0],"assets/assets/tiles/16/52629/29928.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52629/29929.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52629/29930.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52629/29931.png":["1234f4d7438e16fc",13037,0],"assets/assets/tiles/16/52629/29932.png":["268eb13ef6ca2bae",11672,0],"assets/assets/tiles/16/52629/29933.png":["bc5a8da3610034d6",12796,0],"assets/assets/tiles/16/52629/29934.png":["e94ec54c074d2fd7",22273,0],"assets/assets/tiles/16/52629/29935.png":["baf26114ea781815",13129,0],"assets/assets/tiles/16/52629/29936.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52629/29937.png":["4aff72baddad0434",1429,0],"assets/assets/tiles/16/52629/29938.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52630/29928.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52630/29929.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52630/29930.png":["47a8869cdd0c222c",626,0],"assets/assets/tiles/16/52630/29931.png":["f307095325351801",17815,0],"assets/assets/tiles/16/52630/29932.png":["7a580410fd10d719",4491,0],"assets/assets/tiles/16/52630/29933.png":["0e8271c6140fe7c9",14543,0],"assets/assets/tiles/16/52630/29934.png":["cf570a1fe3605f5c",21602,0],"assets/assets/tiles/16/52630/29935.png":["2c82e42aca924b98",21134,0],"assets/assets/tiles/16/52630/29936.png":["712988fea0da5495",1235,0],"assets/assets/tiles/16/52630/29937.png":["3ef6545e6a205e0d",559,0],"assets/assets/tiles/16/52630/29938.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52631/29928.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52631/29929.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52631/29930.png":["927961661f4ca144",1852,0],"assets/assets/tiles/16/52631/29931.png":["7597b6c24cc80bb5",16579,0],"assets/assets/tiles/16/52631/29932.png":["e7215e3547af5855",5427,0],"assets/assets/tiles/16/52631/29933.png":["a75796d0a9a6c088",13245,0],"assets/assets/tiles/16/52631/29934.png":["54c5141b5de628ae",14983,0],"assets/assets/tiles/16/52631/29935.png":["bf12d478adae166c",17532,0],"assets/assets/tiles/16/52631/29936.png":["afe0ca489c33a59f",758,0],"assets/assets/tiles/16/52631/29937.png":["1c77b348765c6629",103,0],"assets/assets/tiles/16/52631/29938.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52632/29928.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52632/29929.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52632/29930.png":["09fb451f1e21b50a",1600,0],"assets/assets/tiles/16/52632/29931.png":["d87f84c68681bc56",18721,0],"assets/assets/tiles/16/52632/29932.png":["1cbee05b2f66c18d",7904,0],"assets/assets/tiles/16/52632/29933.png":["9047fb5e18d35277",5494,0],"assets/assets/tiles/16/52632/29934.png":["0d34662e4035ccc3",8025,0],"assets/assets/tiles/16/52632/29935.png":["ccc12e716d0f2bc1",25606,0],"assets/assets/tiles/16/52632/29936.png":["ce740ac17faf9302",4305,0],"assets/assets/tiles/16/52632/29937.png":["1c77b348765c6629",103,0],"assets/assets/tiles/16/52632/29938.png":["1c77b348765c6629",103,0],"assets/assets/tiles/16/52633/29928.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52633/29929.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52633/29930.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52633/29931.png":["8116d211fbfe4cf3",17707,0],"assets/assets/tiles/16/52633/29932.png":["2731acad6c4f605c",7921,0],"assets/assets/tiles/16/52633/29933.png":["6a46a6736b914213",7845,0],"assets/assets/tiles/16/52633/29934.png":["a8d1562f1cdbce26",11315,0],"assets/assets/tiles/16/52633/29935.png":["4dbfedfbc4413727",31102,0],"assets/assets/tiles/16/52633/29936.png":["a3ed866adec226ad",4170,0],"assets/assets/tiles/16/52633/29937.png":["1c77b348765c6629",103,0],"assets/assets/tiles/16/52633/29938.png":["1c77b348765c6629",103,0],"assets/assets/tiles/16/52634/29928.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52634/29929.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52634/29930.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52634/29931.png":["412a6a8ac02df2f7",16889,0],"assets/assets/tiles/16/52634/29932.png":["84bc23af99fdccd5",8523,0],"assets/assets/tiles/16/52634/29933.png":["efffa861daa2ef0d",5516,0],"assets/assets/tiles/16/52634/29934.png":["e199726a8ed475c4",21964,0],"assets/assets/tiles/16/52634/29935.png":["d9afa17407d024ce",16296,0],"assets/assets/tiles/16/52634/29936.png":["17d279fa2f6b48b8",432,0],"assets/assets/tiles/16/52634/29937.png":["1c77b348765c6629",103,0],"assets/assets/tiles/16/52634/29938.png":["1c77b348765c6629",103,0],"assets/assets/tiles/16/52635/29928.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52635/29929.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52635/29930.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52635/29931.png":["d7f979defce5731b",4332,0],"assets/assets/tiles/16/52635/29932.png":["48e92d392ef87106",15464,0],"assets/assets/tiles/16/52635/29933.png":["63fe8c37128c98e3",19114,0],"assets/assets/tiles/16/52635/29934.png":["ceb068f9e85974d2",17562,0],"assets/assets/tiles/16/52635/29935.png":["10b603bd4efddb33",957,0],"assets/assets/tiles/16/52635/29936.png":["1c77b348765c6629",103,0],"assets/assets/tiles/16/52635/29937.png":["1c77b348765c6629",103,0],"assets/assets/tiles/16/52635/29938.png":["1c77b348765c6629",103,0],"assets/assets/tiles/16/52636/29928.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52636/29929.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52636/29930.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52636/29931.png":["57586c7ce77a8828",3591,0],"assets/assets/tiles/16/52636/29932.png":["cac2a361b4080a4d",19400,0],"assets/assets/tiles/16/52636/29933.png":["be5d11ad185af37e",16899,0],"assets/assets/tiles/16/52636/29934.png":["211abb070d993a96",11495,0],"assets/assets/tiles/16/52636/29935.png":["e2f00bc304f60d8f",2963,0],"assets/assets/tiles/16/52636/29936.png":["1c77b348765c6629",103,0],"assets/assets/tiles/16/52636/29937.png":["1c77b348765c6629",103,0],"assets/assets/tiles/16/52636/29938.png":["1c77b348765c6629",103,0],"assets/assets/tiles/16/52637/29928.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52637/29929.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52637/29930.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52637/29931.png":["71d255be7a19736d",103,0],"assets/assets/tiles/16/52637/29932.png":["4f837c037ae8d4f6",12489,0],"assets/assets/tiles/16/52637/29933.png":["41eb9997f65cb8ef",21883,0],"assets/assets/tiles/16/52637/29934.png":["cc3b545dd6e19f70",21707,0],"assets/assets/tiles/16/52637/29935.png":["2f037f06ed36dc02",21349,0],"assets/assets/tiles/16/52637/29936.png":["e778fb19c28aaa3c",9498,0],"assets/assets/tiles/16/52637/29937.png":["1c77b348765c6629",103,0],"assets/assets/tiles/16/52637/29938.png":["1c77b348765c6629",103,0],"assets/docs/firestore.rules":["ed6bfa74b40fd3dc",7654,0],"assets/fonts/MaterialIcons-Regular.otf":["277389353ad35d45",10484,1],"assets/packages/cupertino_icons/assets/CupertinoIcons.ttf":["4464f5aa68311c02",1172,1],"assets/packages/flutter_map/lib/assets/flutter_map_logo.png":["6051ae42fb505931",2424,1],"assets/packages/lucide_icons_flutter/assets/build_font/LucideVariable-w100.ttf":["600fe0277773f8f9",940,1],"assets/packages/lucide_icons_flutter/assets/build_font/LucideVariable-w200.ttf":["2a99d1864b656122",952,1],"assets/packages/lucide_icons_flutter/assets/build_font/LucideVariable-w300.ttf":["6e95fa2dfdc8c19f",952,1],"assets/packages/lucide_icons_flutter/assets/build_font/LucideVariable-w400.ttf":["d6ba9b9027ec3ea0",952,1],"assets/packages/lucide_icons_flutter/assets/build_font/LucideVariable-w500.ttf":["af7245c72ede9afa",952,1],"assets/packages/lucide_icons_flutter/assets/build_font/LucideVariable-w600.ttf":["abdfca4aac8b8b9b",952,1],"assets/packages/lucide_icons_flutter/assets/lucide.ttf":["22cb5b9afa998bba",56284,1],"assets/shaders/ink_sparkle.frag":["e01b61b394cf66a6",8867,1],"favicon.png":["18f26983177c903c",7507,1],"firebase/config.js":["6855576496e05870",407,1],"firebase/firebase-app-compat.js":["d14f9cccae5025f2",35775,1],"firebase/firebase-messaging-compat.js":["d412408da0f14360",52045,1],"flutter_bootstrap.js":["8be12364c158339a",8100,1],"icons/Icon-192.png":["bfc3a85c8caa9969",41873,1],"icons/Icon-512.png":["1cd90df878b7dfda",191398,0],"icons/Icon-maskable-192.png":["faea5f8d6c5570fa",30159,0],"icons/Icon-maskable-512.png":["c6a10208c1cebafb",138584,0],"icons/apple-touch-icon.png":["362538cccfd97701",38097,0],"icons/splash.webp":["6d3b57116f6bc018",26562,1],"index.html":["af00e4e71f9fad8c",4568,1],"main.dart.js":["82869c265762f297",4129605,1],"manifest.json":["a87797ce77658229",1009,1],"offline.js":["95f2f0af58f6203e",4667,1],"push.js":["f4be11797fed37e4",3534,1],"push_language.js":["1cbaf666c0bf2cb1",1214,1],"version.json":["4fe6eb1d867e143a",86,1],"zxing/zxing.min.js":["d7cc8f69dd70bdcf",336008,0]};

const CACHE = 'lyson-files';
const scope = self.registration.scope;

const keyOf = (path) => new URL(encodeURI(path) + '?h=' + FILES[path][0], scope).href;
const pathOf = (url) => {
  const u = new URL(url);
  const base = new URL(scope);
  if (u.origin !== base.origin || !u.pathname.startsWith(base.pathname)) return null;
  try {
    return decodeURIComponent(u.pathname.slice(base.pathname.length));
  } catch (_) {
    return null;
  }
};
const known = (path) => path !== null && Object.prototype.hasOwnProperty.call(FILES, path);

async function hashOf(buffer) {
  const digest = await crypto.subtle.digest('SHA-256', buffer);
  return [...new Uint8Array(digest)].slice(0, 8).map((b) => b.toString(16).padStart(2, '0')).join('');
}

/** Lưu một file nếu đúng nội dung của bản này. Sai (máy chủ chưa kịp đổi bản) thì báo lỗi, không lưu. */
async function save(path, response) {
  const cache = await caches.open(CACHE);
  if (!response && (await cache.match(keyOf(path)))) return;
  const res = response || (await fetch(new URL(encodeURI(path), scope), { cache: 'no-cache' }));
  if (res.status !== 200) throw new Error(path + ': ' + res.status);
  const body = await res.arrayBuffer();
  if ((await hashOf(body)) !== FILES[path][0]) throw new Error(path + ': sai bản');
  await cache.put(
    keyOf(path),
    new Response(body, {
      headers: { 'Content-Type': res.headers.get('Content-Type') || '', 'Content-Length': String(body.byteLength) },
    })
  );
}

async function saveAll(paths) {
  const queue = [...paths];
  await Promise.all(
    Array.from({ length: 6 }, async () => {
      while (queue.length) await save(queue.shift());
    })
  );
}

self.addEventListener('install', (event) => {
  self.skipWaiting();
  event.waitUntil(saveAll(Object.keys(FILES).filter((p) => FILES[p][2])));
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    (async () => {
      // Bỏ chỗ lưu cũ của Flutter.
      for (const name of await caches.keys()) if (name.startsWith('flutter-')) await caches.delete(name);
      await self.clients.claim();
    })()
  );
});

/** Thay file đã lưu từ bản trước. Chưa tải được bản mới thì giữ bản cũ để vẫn dùng khi mất mạng. */
async function refresh() {
  const cache = await caches.open(CACHE);
  for (const request of await cache.keys()) {
    const path = pathOf(request.url);
    if (known(path)) {
      if (request.url === keyOf(path)) continue;
      try {
        await save(path);
      } catch (_) {
        continue;
      }
    }
    await cache.delete(request);
  }
}

/** Các file chưa lưu; null khi bản này chưa được điền danh sách (chạy thử trên máy). */
async function missing() {
  if (!Object.keys(FILES).length) return null;
  const cache = await caches.open(CACHE);
  const have = new Set((await cache.keys()).map((r) => r.url));
  return Object.keys(FILES)
    .filter((p) => !have.has(keyOf(p)))
    .map((p) => [p, FILES[p][1]]);
}

self.addEventListener('message', (event) => {
  const { cmd, path } = event.data || {};
  const jobs = {
    refresh,
    missing,
    save: () => save(path).then(() => true),
  };
  if (!jobs[cmd]) return;
  const port = event.ports[0];
  event.waitUntil(
    jobs[cmd]().then(
      (value) => port && port.postMessage({ value }),
      (e) => port && port.postMessage({ error: String(e) })
    )
  );
});

/** Trình phát nhạc hỏi từng đoạn (Range); iPhone không phát nếu không được trả đúng đoạn. */
async function part(response, range) {
  const m = /^bytes=(\d*)-(\d*)$/.exec(range || '');
  if (!m || (!m[1] && !m[2])) return response;
  const blob = await response.blob();
  const size = blob.size;
  const start = m[1] ? Number(m[1]) : Math.max(0, size - Number(m[2]));
  const end = m[1] && m[2] ? Math.min(Number(m[2]), size - 1) : size - 1;
  if (start > end) return new Response(null, { status: 416, headers: { 'Content-Range': `bytes */${size}` } });
  return new Response(blob.slice(start, end + 1), {
    status: 206,
    headers: {
      'Content-Type': response.headers.get('Content-Type') || '',
      'Content-Length': String(end - start + 1),
      'Content-Range': `bytes ${start}-${end}/${size}`,
      'Accept-Ranges': 'bytes',
    },
  });
}

async function answer(event, path) {
  const range = event.request.headers.get('range');
  const cache = await caches.open(CACHE);
  const saved = await cache.match(keyOf(path));
  if (saved) return part(saved, range);
  try {
    const res = await fetch(event.request);
    // Ảnh, mảnh bản đồ đã xem thì giữ lại. File nghe chỉ giữ khi bấm "Tải về máy".
    if (!range && res.status === 200) event.waitUntil(save(path, res.clone()).catch(() => {}));
    return res;
  } catch (e) {
    const old = await cache.match(new URL(encodeURI(path), scope).href, { ignoreSearch: true });
    if (old) return part(old, range);
    throw e;
  }
}

self.addEventListener('fetch', (event) => {
  if (event.request.method !== 'GET') return;
  let path = pathOf(event.request.url);
  // Mọi địa chỉ trang (kể cả từ mã QR) đều mở cùng một app.
  if (event.request.mode === 'navigate' && path !== null && !known(path)) path = 'index.html';
  if (known(path)) event.respondWith(answer(event, path));
});
