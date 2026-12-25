'use strict';
const MANIFEST = 'flutter-app-manifest';
const TEMP = 'flutter-temp-cache';
const CACHE_NAME = 'flutter-app-cache';

const RESOURCES = {"firebase-messaging-sw.js": "6fbde053b427b11269addec427e38d45",
"firebase/firebase-messaging-compat.js": "199777a12402ecba9ce843f4271c484d",
"firebase/firebase-app-compat.js": "b7dc739ccb9d4c021438151221c0fe36",
"firebase/VERSION": "d5d2f866fb2d356c967f5e7bd821b1c7",
"firebase/config.js": "34da55fb6fa5eb5210b55cf51353ef5b",
"offline_sw.js": "0ca9ee7f0fdc42eaefc0d386b44ab670",
"push.js": "e367d92d8433744ff6d27209ad26f6a3",
"push_language.js": "cd96504ea5f7e53499e4d5b3130e7e32",
"favicon.png": "9bb045bb55597cb798c3ffdc988d3090",
"canvaskit/canvaskit.js": "26eef3024dbc64886b7f48e1b6fb05cf",
"canvaskit/chromium/canvaskit.js": "b7ba6d908089f706772b2007c37e6da4",
"canvaskit/chromium/canvaskit.js.symbols": "e115ddcfad5f5b98a90e389433606502",
"canvaskit/chromium/canvaskit.wasm": "ea5ab288728f7200f398f60089048b48",
"canvaskit/skwasm.js": "ac0f73826b925320a1e9b0d3fd7da61c",
"canvaskit/canvaskit.js.symbols": "efc2cd87d1ff6c586b7d4c7083063a40",
"canvaskit/skwasm.wasm": "828c26a0b1cc8eb1adacbdd0c5e8bcfa",
"canvaskit/skwasm.js.symbols": "96263e00e3c9bd9cd878ead867c04f3c",
"canvaskit/skwasm.worker.js": "89990e8c92bcb123999aa81f7e203b1c",
"canvaskit/canvaskit.wasm": "e7602c687313cfac5f495c5eac2fb324",
"flutter_bootstrap.js": "edc7015b6b532df523f2d339cc2ad5db",
"assets/NOTICES": "05b46ebd540ecb35765c84483291bf95",
"assets/packages/flutter_map/lib/assets/flutter_map_logo.png": "208d63cc917af9713fc9572bd5c09362",
"assets/packages/lucide_icons_flutter/assets/build_font/LucideVariable-w100.ttf": "42495f76f814ab1c76ac7eb2e149afe6",
"assets/packages/lucide_icons_flutter/assets/build_font/LucideVariable-w500.ttf": "ec4f5028aec63b457b155c2ea6a012b4",
"assets/packages/lucide_icons_flutter/assets/build_font/LucideVariable-w300.ttf": "ef74e4c492e6fd45b28800d758c0bc2a",
"assets/packages/lucide_icons_flutter/assets/build_font/LucideVariable-w600.ttf": "e11e5059c6b369aec3361ce00023db97",
"assets/packages/lucide_icons_flutter/assets/build_font/LucideVariable-w200.ttf": "24a45400591f7901275a083ea7db840d",
"assets/packages/lucide_icons_flutter/assets/build_font/LucideVariable-w400.ttf": "633fccedf9ad6b62f107cd68f54e7774",
"assets/packages/lucide_icons_flutter/assets/lucide.ttf": "0f238a5f619bf48dcdf17ec68ecf6dc9",
"assets/packages/cupertino_icons/assets/CupertinoIcons.ttf": "e986ebe42ef785b27164c36a9abc7818",
"assets/AssetManifest.bin": "536e4d77210acaf79f982aeaae17b8a6",
"assets/assets/images/sights/daobe_thumb.webp": "d3e0accdd282ae0c85c822ad4b9fb876",
"assets/assets/images/sights/thoiloi_thumb.webp": "c8ab4c892814251884cd47b43b4c3f61",
"assets/assets/images/sights/amlinhtu_thumb.webp": "fdb61933f764e052ad5a6b784e735756",
"assets/assets/images/sights/chuahang_3.webp": "31fe197be65582b0e5f620c88b2e5ce6",
"assets/assets/images/sights/chuahang_thumb.webp": "c7b264e65f97f3941d445277257e9b95",
"assets/assets/images/sights/langdonghai_thumb.webp": "889ce9668b6caae1c8a4ee4ec0be124e",
"assets/assets/images/sights/chuaduc_1.webp": "6420c2dc4fff8caa81b85ca9a2f5772a",
"assets/assets/images/sights/mucu_thumb.webp": "21ff0132fc81cf1e30edcaa98fff82ea",
"assets/assets/images/sights/cangca_1.webp": "cbb47f587983b0d9930efe6fa2a395c5",
"assets/assets/images/sights/xola_thumb.webp": "6efe7c0f44571fb863ba7d99ded9fa1b",
"assets/assets/images/sights/thoiloi_2.webp": "1b900bde94843d9fd43ae78d7c01c011",
"assets/assets/images/sights/daobe_1.webp": "57a3d6395ea78cb48196ec62176c797b",
"assets/assets/images/sights/mucu_1.webp": "1554a89224ca9a17c37f537db9786f74",
"assets/assets/images/sights/toi_2.webp": "6a7baef485cf0d759588ba4eb7478135",
"assets/assets/images/sights/xola_1.webp": "cb9b3abeab13fca1bfab39743f13b9ba",
"assets/assets/images/sights/toi_thumb.webp": "ed9c3bd7e75bf231048acbc28c0dd16b",
"assets/assets/images/sights/toi_1.webp": "215ae98f5ed71f080f5e5e25aea285b9",
"assets/assets/images/sights/tovo_thumb.webp": "2e0085fad12a1c83f10dc4c333636533",
"assets/assets/images/sights/thoiloi_1.webp": "1ea5cbf9d18503c3d2df1139e6a5f3fd",
"assets/assets/images/sights/cangca_2.webp": "e070a72918c260afa026b1eb660b6760",
"assets/assets/images/sights/daobe_2.webp": "133b4d924e3191fc670a48db516a8e27",
"assets/assets/images/sights/tovo_1.webp": "34bd80c252a0be7d3865e07a0790928b",
"assets/assets/images/sights/chuahang_1.webp": "2a2f4e183218d6677c07ced2614f5391",
"assets/assets/images/sights/chuahang_2.webp": "18e7570e1cff24cb8cf352d7a61afd1d",
"assets/assets/images/sights/chuaduc_2.webp": "89d2bebb582024b469ef01d0dffbe201",
"assets/assets/images/sights/chuaduc_thumb.webp": "b3f95ac9a9b346424b34a04d5ffd3859",
"assets/assets/images/sights/amlinhtu_1.webp": "b59d7c147cc3f47f62a4a637358534e6",
"assets/assets/images/sights/giengtien_thumb.webp": "b04c84f891844b65bac47abf9983c4cc",
"assets/assets/images/sights/toi_3.webp": "b6ac40fb41d7c8445267b245b6496190",
"assets/assets/images/sights/mucu_2.webp": "f7c748c20f5ab13c54efe92b3f404143",
"assets/assets/images/sights/langdonghai_1.webp": "8677ad5e4488d11c384932674fc40752",
"assets/assets/images/sights/cangca_thumb.webp": "8cad221f9da00faeea6b4b1e76044c20",
"assets/assets/images/sights/giengtien_1.webp": "091d1ad81d419ec8194bbc47b04e03cf",
"assets/assets/brand/logo.webp": "bcae913b2b99d630154ad6981e92859c",
"assets/assets/brand/google_g.png": "6351cab890c2c850ce3b6c3023b47c44",
"assets/assets/audio/sight_tovo_male.mp3": "5f7205ed0e0a6aee7a057fe33d3f15f0",
"assets/assets/audio/sight_daobe_male.mp3": "b6d66a288c0a5971a42c6aabb0cf44e2",
"assets/assets/audio/sight_daobe_female.mp3": "38ede78528009ce2b8e5db5136abcd90",
"assets/assets/audio/story_hoangsa_english.mp3": "5de53bf4153fe9127481be5acb4cf1d0",
"assets/assets/audio/sight_daobe_english.mp3": "998cbfa7cd8aba5b495153c8faab138b",
"assets/assets/audio/story_nuilua_female.mp3": "666126d8f7f48829320eb44cf34e1070",
"assets/assets/audio/sight_thoiloi_english.mp3": "8d079bb42e01525591f6bb393e15622e",
"assets/assets/audio/sight_thoiloi_male.mp3": "71ad898ab63a5c235363628397db79fa",
"assets/assets/audio/sight_tovo_female.mp3": "310861513c25843f358b2fd028d4513e",
"assets/assets/audio/story_nuilua_english.mp3": "3e8bae037a6d7d0be573c1b1bf3f4398",
"assets/assets/audio/story_nuilua_male.mp3": "0f9dee5fcb1bc10baa1d0562cb71acbf",
"assets/assets/audio/sight_chuahang_female.mp3": "0871cfebef754f49e422d2216c07fa86",
"assets/assets/audio/sight_chuahang_male.mp3": "00ceaa47f81cf4c172ebde6c096967f0",
"assets/assets/audio/story_hoangsa_female.mp3": "7444727b49f1ebc5a2c076cf57c93762",
"assets/assets/audio/story_hanhtoi_female.mp3": "56f22a9a3f842eb92937cf5aea75ec6f",
"assets/assets/audio/sight_thoiloi_female.mp3": "3b5253ff8c48c5b8c72f0e377fc8abf9",
"assets/assets/audio/story_hanhtoi_male.mp3": "fea1f5c3dbc36621d15b2eff5a80c611",
"assets/assets/audio/sight_toi_male.mp3": "8631280a61d2d6dca7a2cf15799e7663",
"assets/assets/audio/story_hanhtoi_english.mp3": "e2ecca169d3208d6b6bbf0dfe8087ecf",
"assets/assets/audio/sight_chuahang_english.mp3": "01a1753cb7092c299d366102413f658a",
"assets/assets/audio/sight_toi_english.mp3": "6565ff6e29875d0f6b5fba0b4ee1f36e",
"assets/assets/audio/sight_toi_female.mp3": "b7676cc1db57879bf67403f9d80d2a14",
"assets/assets/audio/sight_tovo_english.mp3": "5996edea8c8e1458a47fb8139e1ee447",
"assets/assets/audio/story_hoangsa_male.mp3": "6a868a22f363526c838b9241b5d846ca",
"assets/assets/data/ferries.json": "6eea202d488db73ed2023a25d53c0436",
"assets/assets/fonts/BeVietnamPro-SemiBold.ttf": "112495fcfeba9b4e78100927b0840ec7",
"assets/assets/fonts/LySonSerif-Bold.ttf": "1d73799a669bc1577b9ffcf96d8f4835",
"assets/assets/fonts/BeVietnamPro-Regular.ttf": "18e226c5cc29201a40e4829c00a2b6ad",
"assets/assets/fonts/BeVietnamPro-Bold.ttf": "ad04301bf90c27f626893d207ab44aef",
"assets/assets/fonts/BeVietnamPro-Medium.ttf": "d6684710695b682cce19b7ba261a179a",
"assets/assets/tiles/13/6579/3741.png": "f3cf8c3c65fc410713ba369b3701a199",
"assets/assets/tiles/13/6579/3742.png": "acb98f13f2f2158ffe787f790884dc80",
"assets/assets/tiles/13/6578/3741.png": "34f5f1ebba76ecddbd7c991554f622f9",
"assets/assets/tiles/13/6578/3740.png": "f26efc93be1e2c5b3f69332eecb68bf4",
"assets/assets/tiles/13/6578/3742.png": "f8217eb86a36502aa9e5c7d62290e182",
"assets/assets/tiles/13/6577/3741.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/13/6577/3740.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/13/6577/3742.png": "2a638f488d0bc100899da042443b527f",
"assets/assets/tiles/14/13157/7482.png": "51b1c47e235940434690cddf6c239693",
"assets/assets/tiles/14/13157/7483.png": "fe99d5873f307768d370cd5d245146ce",
"assets/assets/tiles/14/13157/7484.png": "25a96da68079d4a85bf6bdc679361ea7",
"assets/assets/tiles/14/13156/7481.png": "70a892567fa137cb9732fc0ff17b254f",
"assets/assets/tiles/14/13156/7482.png": "97cd2ced728b78bdc70cd6f03a7d3b53",
"assets/assets/tiles/14/13156/7480.png": "e830eca3f570efb2d2b89870868b03b4",
"assets/assets/tiles/14/13156/7483.png": "c149b558a22cf302b9c1f11b2b6a9a92",
"assets/assets/tiles/14/13156/7484.png": "4744b61e75d7c1f61589333eeb45a836",
"assets/assets/tiles/14/13155/7481.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/14/13155/7482.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/14/13155/7480.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/14/13155/7483.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/14/13155/7484.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/14/13159/7482.png": "d7cd56063574f10c4b1a2456b196af51",
"assets/assets/tiles/14/13159/7483.png": "770b2720660690d2eda432e902202785",
"assets/assets/tiles/14/13159/7484.png": "d5f2f13a4d8bfa3bfa81b0b96a75eec0",
"assets/assets/tiles/14/13158/7482.png": "f0b66ed77c043a5c8c91eca5323e5361",
"assets/assets/tiles/14/13158/7483.png": "a724e40bd0b103118dd638cc63b90431",
"assets/assets/tiles/14/13158/7484.png": "6838815ae737b8e8f7d64b1b49042d27",
"assets/assets/tiles/15/26311/14968.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/15/26311/14969.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/15/26311/14964.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/15/26311/14965.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/15/26311/14962.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/15/26311/14963.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/15/26311/14967.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/15/26311/14961.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/15/26311/14966.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/15/26316/14968.png": "27a3994d8d640fe2ded2074122fde343",
"assets/assets/tiles/15/26316/14969.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/15/26316/14964.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/15/26316/14965.png": "67e801d47b1abf4b69acd45a70253a2f",
"assets/assets/tiles/15/26316/14967.png": "e042c32016313cf84033cf1b7703bef0",
"assets/assets/tiles/15/26316/14966.png": "e7d6edf1347e912aa4304f8942e56616",
"assets/assets/tiles/15/26317/14968.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/15/26317/14969.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/15/26317/14964.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/15/26317/14965.png": "5ee8f58be3d48accf366b1db6f1cd37c",
"assets/assets/tiles/15/26317/14967.png": "68b3748f83ba35af9a523d103edaa044",
"assets/assets/tiles/15/26317/14966.png": "6084e199007eb2be0c6138bff6b352d3",
"assets/assets/tiles/15/26314/14968.png": "867b4b74a8d29ee9256ffe0588128f28",
"assets/assets/tiles/15/26314/14969.png": "175ae263f481783ab535b55b414f5dc4",
"assets/assets/tiles/15/26314/14964.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/15/26314/14965.png": "408ba02d9677222f75db4c3eaae169af",
"assets/assets/tiles/15/26314/14967.png": "46479acea8195eaddc32906c1166ca0b",
"assets/assets/tiles/15/26314/14966.png": "8deba74eacf47a05a69bb9cb635ec917",
"assets/assets/tiles/15/26315/14968.png": "b18b37dd6b0bfb96177d2dc434071ee1",
"assets/assets/tiles/15/26315/14969.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/15/26315/14964.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/15/26315/14965.png": "92485eeff8ec21337174eb133214b0c8",
"assets/assets/tiles/15/26315/14967.png": "c4e9902b3b0005d3943954e6675473ec",
"assets/assets/tiles/15/26315/14966.png": "04e8c7aa5b61104aa1b139f88a75e8dc",
"assets/assets/tiles/15/26313/14968.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/15/26313/14969.png": "35223aa9219f6afbc29d1c82a6038038",
"assets/assets/tiles/15/26313/14964.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/15/26313/14965.png": "c33d1cb0cfcf1fbd59e98c284143ff3c",
"assets/assets/tiles/15/26313/14962.png": "221130d0e0c0f63959333fb00a4bd18c",
"assets/assets/tiles/15/26313/14963.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/15/26313/14967.png": "b0f0d0827179ce3cbf1a3291d7e345e7",
"assets/assets/tiles/15/26313/14961.png": "bd7418efb151f4568b21a47b3859863c",
"assets/assets/tiles/15/26313/14966.png": "de181ca1b33a26e2ac0b2257ba77c512",
"assets/assets/tiles/15/26318/14968.png": "4d7acc357192d4510a87971bb3eb8de0",
"assets/assets/tiles/15/26318/14969.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/15/26318/14964.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/15/26318/14965.png": "65cc2880861abd13d2fd3e665c094dd2",
"assets/assets/tiles/15/26318/14967.png": "1fbc5a8c71f30cc2163da25a2227df1d",
"assets/assets/tiles/15/26318/14966.png": "db0962f5cfc7196e9f7b1f6bd00d7bcf",
"assets/assets/tiles/15/26312/14968.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/15/26312/14969.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/15/26312/14964.png": "e29ebf3dfc635eba0a94725dc4e58f88",
"assets/assets/tiles/15/26312/14965.png": "a0cf8075f9e269013826c6de21dedd93",
"assets/assets/tiles/15/26312/14962.png": "119f9508c64d7dd3ccf3b43d50124672",
"assets/assets/tiles/15/26312/14963.png": "14d64513e66eb088e6847c8e71eba3a3",
"assets/assets/tiles/15/26312/14967.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/15/26312/14961.png": "dd5c5bc986b8206b753ae9c08245679a",
"assets/assets/tiles/15/26312/14966.png": "956a7e88d93aedd4e2616a3e6a172df5",
"assets/assets/tiles/12/3289/1871.png": "2b51cba9aeda7cb027395a9a4a3e1a88",
"assets/assets/tiles/12/3289/1870.png": "cf1ab02f6d76ded6c46987edeaa47db1",
"assets/assets/tiles/12/3288/1871.png": "7a0749ec403d1ccf93951aa18694eadc",
"assets/assets/tiles/12/3288/1870.png": "22efeb43f0ca75a5761d5d6f58cd9022",
"assets/assets/tiles/16/52633/29935.png": "4f0fb558e6689035659ac7dd2cd16ff4",
"assets/assets/tiles/16/52633/29933.png": "f743b1bad1e1c2cb5ce8ebd7b145d71a",
"assets/assets/tiles/16/52633/29931.png": "3b737a2f6277f7b3fb2e48f134eb5891",
"assets/assets/tiles/16/52633/29936.png": "e5e5bfbc981607d4237931b0baff34ae",
"assets/assets/tiles/16/52633/29928.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52633/29938.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/16/52633/29929.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52633/29932.png": "ba5005328e570c936004cae0896b916e",
"assets/assets/tiles/16/52633/29930.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52633/29934.png": "aa8d416bfb1c07482ad703eb52bcb9e3",
"assets/assets/tiles/16/52633/29937.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/16/52629/29935.png": "18f7632fe40808a99e522e7c17fd6e9c",
"assets/assets/tiles/16/52629/29933.png": "77c8df2448907391bca05e796d869125",
"assets/assets/tiles/16/52629/29931.png": "f9d0b52725c61f59b5a888dd72c33c60",
"assets/assets/tiles/16/52629/29936.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52629/29928.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52629/29938.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52629/29929.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52629/29932.png": "b454577807f003d170a41e23292d7efb",
"assets/assets/tiles/16/52629/29930.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52629/29934.png": "a49d4f5480a81f66bf8260cad6d1b9ba",
"assets/assets/tiles/16/52629/29937.png": "a582252441042ebdfa260a74b279e972",
"assets/assets/tiles/16/52636/29935.png": "bc786a5f4e82753e47dc089b3932a79e",
"assets/assets/tiles/16/52636/29933.png": "b291993a8ed6601b0c879c5062714e65",
"assets/assets/tiles/16/52636/29931.png": "6bdb637496d9f3b94e5f644508fb9564",
"assets/assets/tiles/16/52636/29936.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/16/52636/29928.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52636/29938.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/16/52636/29929.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52636/29932.png": "fa110eaa709cf72196b3b11fa0a0bd80",
"assets/assets/tiles/16/52636/29930.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52636/29934.png": "f124440f3e1271106091561c813519f5",
"assets/assets/tiles/16/52636/29937.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/16/52622/29935.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52622/29933.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52622/29931.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52622/29936.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52622/29928.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52622/29938.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52622/29929.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52622/29932.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52622/29930.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52622/29934.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52622/29937.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52628/29935.png": "4b36171803d21c2859ef552214d6bb5c",
"assets/assets/tiles/16/52628/29933.png": "8bde3643eea2d45453b9dd67aeefc919",
"assets/assets/tiles/16/52628/29931.png": "750049c06ebd992d89f255e0d9291169",
"assets/assets/tiles/16/52628/29936.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52628/29928.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52628/29938.png": "b11ab625dea1284f51aeed3d5a0883b3",
"assets/assets/tiles/16/52628/29929.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52628/29932.png": "ec00b439d8f36609882f324a566421cd",
"assets/assets/tiles/16/52628/29930.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52628/29934.png": "9a4477e84a2e138eb7a22a004bc00fda",
"assets/assets/tiles/16/52628/29937.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52635/29935.png": "9fb7cc16f0763ed2256f99d4f87c863d",
"assets/assets/tiles/16/52635/29933.png": "4621968f929b6a8e5419f379eaba0478",
"assets/assets/tiles/16/52635/29931.png": "9b8eaa135de20bc7f6134c7b55110bae",
"assets/assets/tiles/16/52635/29936.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/16/52635/29928.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52635/29938.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/16/52635/29929.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52635/29932.png": "7c1c6552704774066165f8123ecd2ea2",
"assets/assets/tiles/16/52635/29930.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52635/29934.png": "76f3db67f9b86eaa2163aad435bc0df1",
"assets/assets/tiles/16/52635/29937.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/16/52627/29923.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52627/29935.png": "9e5e98b71b19f7f5af7ce4b4b5558506",
"assets/assets/tiles/16/52627/29926.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52627/29933.png": "5aba01d9979ed7ae7d6ca312d80151b0",
"assets/assets/tiles/16/52627/29931.png": "d6e4f2ee6e671b540fdebebf435099dc",
"assets/assets/tiles/16/52627/29925.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52627/29936.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52627/29928.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52627/29938.png": "2fc7116c854f438e5ecabcc8c9fee9ca",
"assets/assets/tiles/16/52627/29929.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52627/29924.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52627/29932.png": "c6bab5bdcf8aa59d101db3fe8ec5bdc6",
"assets/assets/tiles/16/52627/29930.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52627/29934.png": "025f787c5c1fddb741a28128f06e27df",
"assets/assets/tiles/16/52627/29937.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/16/52630/29935.png": "8057f3bf0bfb74c8f7f5c61b6e6f06af",
"assets/assets/tiles/16/52630/29933.png": "370e7293bb32e1afd7e4e79c4e772076",
"assets/assets/tiles/16/52630/29931.png": "201e3f01aba7de419c99b429cfb13e25",
"assets/assets/tiles/16/52630/29936.png": "f4aea0e5587ecca4e8ac64925272477d",
"assets/assets/tiles/16/52630/29928.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52630/29938.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52630/29929.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52630/29932.png": "f7852aacec6ec7ef40073a4b4485354c",
"assets/assets/tiles/16/52630/29930.png": "b5c55005e94744a9aecb2358728eb6af",
"assets/assets/tiles/16/52630/29934.png": "c0d9151f97928236e6931d30ebbb6a5e",
"assets/assets/tiles/16/52630/29937.png": "cc8810ca1ce649e0cffa49be464f53e8",
"assets/assets/tiles/16/52632/29935.png": "cebada8acef0d91aa82fef4b40fe5666",
"assets/assets/tiles/16/52632/29933.png": "c00de3983b03db60e4e2e496beeee0a7",
"assets/assets/tiles/16/52632/29931.png": "9c937f92761350e365979389b14d0b89",
"assets/assets/tiles/16/52632/29936.png": "7b1af1e0a3c5bb9c9ae8dc91da5b5df3",
"assets/assets/tiles/16/52632/29928.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52632/29938.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/16/52632/29929.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52632/29932.png": "7f224da68debc1b3c42213ac81b2a221",
"assets/assets/tiles/16/52632/29930.png": "a437cafbb150a57c40f5e0d26810fb8f",
"assets/assets/tiles/16/52632/29934.png": "3ed2c36cc948b9e43d3a14a6dfd7a523",
"assets/assets/tiles/16/52632/29937.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/16/52624/29923.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52624/29935.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52624/29926.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52624/29933.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52624/29931.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52624/29925.png": "5f7a222bdeca595b07f2ad2552103d21",
"assets/assets/tiles/16/52624/29936.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52624/29928.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52624/29938.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52624/29929.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52624/29924.png": "9ebf45a9489fba89d4e675868e644ae3",
"assets/assets/tiles/16/52624/29932.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52624/29930.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52624/29934.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52624/29937.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52625/29923.png": "57e6841f4d03adf21d1ff80d075fd9bc",
"assets/assets/tiles/16/52625/29935.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52625/29926.png": "9f5afd80280c96a99b339269e258e203",
"assets/assets/tiles/16/52625/29933.png": "0502d2f117aa2ca9e5156db0d86144c1",
"assets/assets/tiles/16/52625/29931.png": "28b16a447c890735d6fd617d1883cbc4",
"assets/assets/tiles/16/52625/29925.png": "95b907f16eed21fc00fccfac70383823",
"assets/assets/tiles/16/52625/29936.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/16/52625/29928.png": "85fa1baa31fc0e98a8f725226ad6cbf4",
"assets/assets/tiles/16/52625/29938.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52625/29929.png": "f10c137170e79e3b9407f16f18f5c224",
"assets/assets/tiles/16/52625/29924.png": "94268074109595a4e5b4db1a1823cf9a",
"assets/assets/tiles/16/52625/29932.png": "30bf7dd3200bc0279e685ba3c65e0eda",
"assets/assets/tiles/16/52625/29930.png": "ea87e8385d5238bbbd9acd33c1e623e0",
"assets/assets/tiles/16/52625/29934.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52625/29937.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/16/52623/29923.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52623/29935.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52623/29926.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52623/29933.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52623/29931.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52623/29925.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52623/29936.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52623/29928.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52623/29938.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52623/29929.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52623/29924.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52623/29932.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52623/29930.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52623/29934.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52623/29937.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52631/29935.png": "5a03672eec6e7aa7da0839f062ec9fb0",
"assets/assets/tiles/16/52631/29933.png": "fcf3435d4e94332e97274018bff34ec1",
"assets/assets/tiles/16/52631/29931.png": "70169c475f4c5e26462956845c2e58c8",
"assets/assets/tiles/16/52631/29936.png": "cad573191a201e37348bb8861bdae4b0",
"assets/assets/tiles/16/52631/29928.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52631/29938.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52631/29929.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52631/29932.png": "dd2053f5a8e9c2aa1d55ff2b0572a30b",
"assets/assets/tiles/16/52631/29930.png": "b2c073f5ea55d6e5e0808f68b7a34a7a",
"assets/assets/tiles/16/52631/29934.png": "9e64b287a780a9c200dca32a736356d5",
"assets/assets/tiles/16/52631/29937.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/16/52637/29935.png": "07a8a9684f35051ea7f5559dff4b0d2c",
"assets/assets/tiles/16/52637/29933.png": "63c0843ff7a1aff7a986779d1979f9ae",
"assets/assets/tiles/16/52637/29931.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52637/29936.png": "0e7712fc1a436cc33cb6e9705e33500a",
"assets/assets/tiles/16/52637/29928.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52637/29938.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/16/52637/29929.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52637/29932.png": "80b32fb1c53af0063c956f1d3735921d",
"assets/assets/tiles/16/52637/29930.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52637/29934.png": "53e7b8229c590f99badc2f24861f09ea",
"assets/assets/tiles/16/52637/29937.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/16/52634/29935.png": "83043b9a8cbe84fa8cc714c2cc6b083d",
"assets/assets/tiles/16/52634/29933.png": "32b246ff85808afe542df0b4a9109d47",
"assets/assets/tiles/16/52634/29931.png": "bcea7f05f5371b6b0d951126533d2e44",
"assets/assets/tiles/16/52634/29936.png": "9ce89958759d4659229ed0c9cfaff49a",
"assets/assets/tiles/16/52634/29928.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52634/29938.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/16/52634/29929.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52634/29932.png": "3c82b86361cffaaa1937e29a01cd593e",
"assets/assets/tiles/16/52634/29930.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52634/29934.png": "a998ce3ca17b796cdc4f988837961afd",
"assets/assets/tiles/16/52634/29937.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/16/52626/29923.png": "9e275c99937f0a3de89047b33c5b72c8",
"assets/assets/tiles/16/52626/29935.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52626/29926.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52626/29933.png": "fee395a1e11c49ec9f678c7ca94a30ce",
"assets/assets/tiles/16/52626/29931.png": "6392fe52e403f7920959557bdef08634",
"assets/assets/tiles/16/52626/29925.png": "a4df1e7673a8cd777bb523e7f5f4a7b1",
"assets/assets/tiles/16/52626/29936.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/16/52626/29928.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52626/29938.png": "87fc8ea1962e8d562f90c3893be24bda",
"assets/assets/tiles/16/52626/29929.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52626/29924.png": "5e7e88a406c44bdd0f964f692ba01ebc",
"assets/assets/tiles/16/52626/29932.png": "07a8a9684f35051ea7f5559dff4b0d2c",
"assets/assets/tiles/16/52626/29930.png": "ef520345a5949a02fad0e680aa24f471",
"assets/assets/tiles/16/52626/29934.png": "578d5c87a966664ced7aa9040c58ba4b",
"assets/assets/tiles/16/52626/29937.png": "ef520345a5949a02fad0e680aa24f471",
"assets/FontManifest.json": "864039d156485e14bc9ce014725a1c31",
"assets/AssetManifest.json": "2fcfc801ada7fdc1af2c79f7bb44560c",
"assets/fonts/MaterialIcons-Regular.otf": "8b76d3d408275ff9852924c29274626d",
"assets/AssetManifest.bin.json": "333dc01a5ed7fb2fadb445a0fd4e2abd",
"assets/shaders/ink_sparkle.frag": "ecc85a2e95f5e9f53123dcaf8cb9b6ce",
"assets/docs/firestore.rules": "60e42bbbfa95fcbe2cbc3d3068fd8d00",
"index.html": "3553821dc8e668a44bc28452b3576394",
"/": "3553821dc8e668a44bc28452b3576394",
"flutter.js": "4b2350e14c6650ba82871f60906437ea",
"main.dart.js": "3ea67baa8112ac9f8ee9c2e66250b104",
"manifest.json": "77f6787fb59c1bf07e27e5e7001a862f",
"icons/Icon-512.png": "87d852c367bd1f29b9142bdd063e6b63",
"icons/splash.webp": "b1a9820178b3f4e2ce1b95b1a5b83d67",
"icons/Icon-maskable-512.png": "91077f096a62b6b306608d1288f271ac",
"icons/Icon-maskable-192.png": "8e9f348462fb0306e55fe40048717a65",
"icons/Icon-192.png": "a55a0cca1883d93bb5e4f976f418d570",
"icons/apple-touch-icon.png": "ecfd63aa3fd51310f8c18c8491d58b39",
"version.json": "33320e2277c544addb596d4aad65c9a4",
"offline.js": "f3dc901a1cdb069d6f8f4751857de5a0",
"zxing/zxing.min.js": "bc4aee4e60193999c1917a1e14715007",
"zxing/LICENSE": "c0d136eb115307c4b00b55c527952fd5"};
// The application shell files that are downloaded before a service worker can
// start.
const CORE = ["main.dart.js",
"index.html",
"flutter_bootstrap.js",
"assets/AssetManifest.bin.json",
"assets/FontManifest.json"];

// During install, the TEMP cache is populated with the application shell files.
self.addEventListener("install", (event) => {
  self.skipWaiting();
  return event.waitUntil(
    caches.open(TEMP).then((cache) => {
      return cache.addAll(
        CORE.map((value) => new Request(value, {'cache': 'reload'})));
    })
  );
});
// During activate, the cache is populated with the temp files downloaded in
// install. If this service worker is upgrading from one with a saved
// MANIFEST, then use this to retain unchanged resource files.
self.addEventListener("activate", function(event) {
  return event.waitUntil(async function() {
    try {
      var contentCache = await caches.open(CACHE_NAME);
      var tempCache = await caches.open(TEMP);
      var manifestCache = await caches.open(MANIFEST);
      var manifest = await manifestCache.match('manifest');
      // When there is no prior manifest, clear the entire cache.
      if (!manifest) {
        await caches.delete(CACHE_NAME);
        contentCache = await caches.open(CACHE_NAME);
        for (var request of await tempCache.keys()) {
          var response = await tempCache.match(request);
          await contentCache.put(request, response);
        }
        await caches.delete(TEMP);
        // Save the manifest to make future upgrades efficient.
        await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
        // Claim client to enable caching on first launch
        self.clients.claim();
        return;
      }
      var oldManifest = await manifest.json();
      var origin = self.location.origin;
      for (var request of await contentCache.keys()) {
        var key = request.url.substring(origin.length + 1);
        if (key == "") {
          key = "/";
        }
        // If a resource from the old manifest is not in the new cache, or if
        // the MD5 sum has changed, delete it. Otherwise the resource is left
        // in the cache and can be reused by the new service worker.
        if (!RESOURCES[key] || RESOURCES[key] != oldManifest[key]) {
          await contentCache.delete(request);
        }
      }
      // Populate the cache with the app shell TEMP files, potentially overwriting
      // cache files preserved above.
      for (var request of await tempCache.keys()) {
        var response = await tempCache.match(request);
        await contentCache.put(request, response);
      }
      await caches.delete(TEMP);
      // Save the manifest to make future upgrades efficient.
      await manifestCache.put('manifest', new Response(JSON.stringify(RESOURCES)));
      // Claim client to enable caching on first launch
      self.clients.claim();
      return;
    } catch (err) {
      // On an unhandled exception the state of the cache cannot be guaranteed.
      console.error('Failed to upgrade service worker: ' + err);
      await caches.delete(CACHE_NAME);
      await caches.delete(TEMP);
      await caches.delete(MANIFEST);
    }
  }());
});
// The fetch handler redirects requests for RESOURCE files to the service
// worker cache.
self.addEventListener("fetch", (event) => {
  if (event.request.method !== 'GET') {
    return;
  }
  var origin = self.location.origin;
  var key = event.request.url.substring(origin.length + 1);
  // Redirect URLs to the index.html
  if (key.indexOf('?v=') != -1) {
    key = key.split('?v=')[0];
  }
  if (event.request.url == origin || event.request.url.startsWith(origin + '/#') || key == '') {
    key = '/';
  }
  // If the URL is not the RESOURCE list then return to signal that the
  // browser should take over.
  if (!RESOURCES[key]) {
    return;
  }
  // If the URL is the index.html, perform an online-first request.
  if (key == '/') {
    return onlineFirst(event);
  }
  event.respondWith(caches.open(CACHE_NAME)
    .then((cache) =>  {
      return cache.match(event.request).then((response) => {
        // Either respond with the cached resource, or perform a fetch and
        // lazily populate the cache only if the resource was successfully fetched.
        return response || fetch(event.request).then((response) => {
          if (response && Boolean(response.ok)) {
            cache.put(event.request, response.clone());
          }
          return response;
        });
      })
    })
  );
});
self.addEventListener('message', (event) => {
  // SkipWaiting can be used to immediately activate a waiting service worker.
  // This will also require a page refresh triggered by the main worker.
  if (event.data === 'skipWaiting') {
    self.skipWaiting();
    return;
  }
  if (event.data === 'downloadOffline') {
    downloadOffline();
    return;
  }
});
// Download offline will check the RESOURCES for all files not in the cache
// and populate them.
async function downloadOffline() {
  var resources = [];
  var contentCache = await caches.open(CACHE_NAME);
  var currentContent = {};
  for (var request of await contentCache.keys()) {
    var key = request.url.substring(origin.length + 1);
    if (key == "") {
      key = "/";
    }
    currentContent[key] = true;
  }
  for (var resourceKey of Object.keys(RESOURCES)) {
    if (!currentContent[resourceKey]) {
      resources.push(resourceKey);
    }
  }
  return contentCache.addAll(resources);
}
// Attempt to download the resource online before falling back to
// the offline cache.
function onlineFirst(event) {
  return event.respondWith(
    fetch(event.request).then((response) => {
      return caches.open(CACHE_NAME).then((cache) => {
        cache.put(event.request, response.clone());
        return response;
      });
    }).catch((error) => {
      return caches.open(CACHE_NAME).then((cache) => {
        return cache.match(event.request).then((response) => {
          if (response != null) {
            return response;
          }
          throw error;
        });
      });
    })
  );
}
