// The pages in Shift_JIS, in two sets. fetch.mjs, readability.mjs and compare.mjs
// take the name of a set.
//
// The pages of "japanese" come from GitHub, each at one commit: a novel of Aozora
// Bunko, and a menu of the same site with little prose. The page of "kakaku" is the
// front page of a shop guide, in the copy that the Wayback Machine made of it on one
// day. Nobody else has this copy, and the archive often refuses to answer.
//
// A page that may differ from what Readability finds has the reason and the
// differences, as in explained.json.
export const sets = {
  japanese: {
    novel: {
      address: 'https://raw.githubusercontent.com/takahashim/aozorabunko_html/de24369241d095792a8fb3af9155df231df9baae/cards/000148/files/789_14547.html',
      sha256: '6d6f183529b1c4d87941e5d8c44a8d012beeedaba1cbe0fb5e586fcf38bd46df',
      explained: {
        reason: 'The page names its language only in xml:lang, which Readability does not read.',
        differences: ['lang: "ja" in place of null']
      }
    },
    menu: {
      address: 'https://raw.githubusercontent.com/yutannihilation/aozorabunko_wo_zip/6a1db03d0536e5bd51b00024bf9a3da134db692c/houritsu.html',
      sha256: 'cbfa9929e9de345b2059d44f69985a4a1c3c36d29a5063f3f0cdd8d5f3621b22'
    }
  },
  // The letters id_ in the address ask for the page as its server sent it.
  kakaku: {
    kakaku: {
      address: 'https://web.archive.org/web/20261225040047id_/https://kakaku.com/',
      sha256: 'ce08b0b10d0c24f698cca83c0eb842f9b6f1f7856aad08de1d22aad6c2116f1e'
    }
  }
}
