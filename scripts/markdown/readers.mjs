// The programs that read Markdown.
import { HtmlRenderer, Parser } from 'commonmark'
import { micromark } from 'micromark'
import { gfmStrikethrough, gfmStrikethroughHtml } from 'micromark-extension-gfm-strikethrough'
import { gfmTable, gfmTableHtml } from 'micromark-extension-gfm-table'
import { gfmTaskListItem, gfmTaskListItemHtml } from 'micromark-extension-gfm-task-list-item'

const parser = new Parser()
const renderer = new HtmlRenderer()

export const readCommonMark = markdown => renderer.render(parser.parse(markdown))

// micromark 4.0.3 reads code and HTML after a text in a tight item well, but
// leaves their line feeds out: it still drops those after the text.
const partsOfItems = {
  enter: {
    htmlFlow() {
      this.setData('slurpAllLineEndings')
      this.lineEndingIfNeeded()
      this.setData('ignoreEncode', true)
    },
    codeIndented() {
      this.setData('slurpAllLineEndings')
      this.lineEndingIfNeeded()
      this.tag('<pre><code>')
    },
    codeFenced() {
      this.setData('slurpAllLineEndings')
      this.lineEndingIfNeeded()
      this.tag('<pre><code')
      this.setData('fencesCount', 0)
    },
  },
}

export const readGitHub = markdown => micromark(markdown, {
  allowDangerousHtml: true,
  allowDangerousProtocol: true,
  extensions: [gfmTable(), gfmStrikethrough(), gfmTaskListItem()],
  htmlExtensions: [gfmTableHtml(), gfmStrikethroughHtml(), gfmTaskListItemHtml(), partsOfItems],
})
