// The programs that read Markdown.
import { HtmlRenderer, Parser } from 'commonmark'
import { micromark } from 'micromark'
import { gfmStrikethrough, gfmStrikethroughHtml } from 'micromark-extension-gfm-strikethrough'
import { gfmTable, gfmTableHtml } from 'micromark-extension-gfm-table'
import { gfmTaskListItem, gfmTaskListItemHtml } from 'micromark-extension-gfm-task-list-item'

const parser = new Parser()
const renderer = new HtmlRenderer()

export const readCommonMark = markdown => renderer.render(parser.parse(markdown))

export const readGitHub = markdown => micromark(markdown, {
  allowDangerousHtml: true,
  allowDangerousProtocol: true,
  extensions: [gfmTable(), gfmStrikethrough(), gfmTaskListItem()],
  htmlExtensions: [gfmTableHtml(), gfmStrikethroughHtml(), gfmTaskListItemHtml()],
})
