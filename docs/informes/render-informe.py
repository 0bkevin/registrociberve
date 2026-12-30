import json, re, html
from pathlib import Path
from reportlab.platypus import SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle, PageBreak, Flowable, CondPageBreak
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib import colors
from reportlab.lib.enums import TA_LEFT
from reportlab.lib.pagesizes import letter
from reportlab.pdfbase import pdfmetrics
from reportlab.pdfbase.ttfonts import TTFont
from pypdf import PdfReader

ROOT = Path(__file__).resolve().parent
PROJECT = ROOT.parent.parent
OUTPUT = PROJECT / 'output/pdf/informe-ciberseguridad-venezuela-2026.pdf'
OUTPUT.parent.mkdir(parents=True, exist_ok=True)
report = json.loads((ROOT/'informe-ciberseguridad-venezuela-2026.json').read_text())
font_dir = Path('/System/Library/Fonts/Supplemental')
for name, file in [('Arial','Arial.ttf'),('Arial-Bold','Arial Bold.ttf'),('Arial-Italic','Arial Italic.ttf'),('Arial-BoldItalic','Arial Bold Italic.ttf')]:
    pdfmetrics.registerFont(TTFont(name, str(font_dir/file)))
pdfmetrics.registerFontFamily('Arial', normal='Arial', bold='Arial-Bold', italic='Arial-Italic', boldItalic='Arial-BoldItalic')
styles = getSampleStyleSheet()
styles.add(ParagraphStyle(name='BodyReport', fontName='Arial',fontSize=11.2,leading=16.5,spaceAfter=10,textColor=colors.black,allowWidows=0,allowOrphans=0))
styles.add(ParagraphStyle(name='ReportTitle',fontName='Arial-Bold',fontSize=25,leading=29,spaceAfter=15,textColor=colors.black))
styles.add(ParagraphStyle(name='ReportSubtitle',fontName='Arial',fontSize=14,leading=19,spaceAfter=15,textColor=colors.black))
styles.add(ParagraphStyle(name='ReportMeta',fontName='Arial',fontSize=10,leading=14,spaceAfter=8,textColor=colors.HexColor('#4b5563')))
styles.add(ParagraphStyle(name='ReportH1',fontName='Arial-Bold',fontSize=16,leading=21,spaceBefore=20,spaceAfter=12,keepWithNext=True,textColor=colors.black))
styles.add(ParagraphStyle(name='ReportH2',fontName='Arial-Bold',fontSize=12.5,leading=17,spaceBefore=13,spaceAfter=8,keepWithNext=True,textColor=colors.black))
styles.add(ParagraphStyle(name='CaptionReport',fontName='Arial-Bold',fontSize=10.5,leading=14,spaceBefore=13,spaceAfter=7,keepWithNext=False,textColor=colors.black))
styles.add(ParagraphStyle(name='NoteReport',fontName='Arial',fontSize=9,leading=12.5,spaceBefore=6,spaceAfter=13,textColor=colors.HexColor('#4b5563')))
styles.add(ParagraphStyle(name='CellReport',fontName='Arial',fontSize=10,leading=13.5,textColor=colors.black))
styles.add(ParagraphStyle(name='CellHeader',fontName='Arial-Bold',fontSize=10,leading=13.5,textColor=colors.black))
styles.add(ParagraphStyle(name='ReferenceReport',fontName='Arial',fontSize=11,leading=22,leftIndent=36,firstLineIndent=-36,spaceAfter=0,textColor=colors.black,splitLongWords=True,allowWidows=0,allowOrphans=0))
styles.add(ParagraphStyle(name='TocReport',fontName='Arial',fontSize=11.2,leading=17,spaceAfter=8,textColor=colors.black))

def normalize(text):
    return text.replace('\u2011','-').replace('\u2013','-').replace('\u2014','-')

def para(text, style='BodyReport'):
    return Paragraph(normalize(text), styles[style])

class ReportDoc(SimpleDocTemplate):
    def afterFlowable(self, flowable):
        if hasattr(flowable,'report_heading'):
            text, level, key = flowable.report_heading
            self.canv.bookmarkPage(key)
            self.canv.addOutlineEntry(text,key,level=level,closed=False)

class BarChart(Flowable):
    def __init__(self, values):
        Flowable.__init__(self)
        self.values=values;self.width=504;self.height=103
    def draw(self):
        c=self.canv
        for i,item in enumerate(self.values):
            y=75-i*43
            c.setFont('Arial',10);c.setFillColor(colors.black)
            c.drawString(0,y+4,item['label'])
            w=item['value']/92*250
            c.setFillColor(colors.HexColor('#436b88'));c.rect(210,y,w,21,fill=1,stroke=0)
            c.setFillColor(colors.black);c.setFont('Arial-Bold',11);c.drawString(210+w+8,y+5,str(item['value']))

story=[]
story.extend([para(report['institution'],'ReportMeta'),para(report['status'],'ReportMeta'),Spacer(1,10),para(report['title'],'ReportTitle'),para(report['subtitle'],'ReportSubtitle'),para('Corte de evidencia '+report['date']+'<br/>'+report['version'],'ReportMeta'),Spacer(1,8)])
heading_number=0
for block in report['blocks']:
    kind=block['kind']
    if kind=='heading':
        if block['text']=='1 Alcance y método':
            story.append(para('Contenido','ReportH1'))
            links = [para(f'<a href="#section-{i}">{html.escape(b["text"])}</a>','TocReport') for i,b in enumerate([b for b in report['blocks'] if b['kind']=='heading' and b['level']==1])]
            links.append(para('<a href="#references">Referencias</a>','TocReport'))
            half = (len(links)+1)//2
            toc_rows = [[links[i],links[i+half] if i+half<len(links) else ''] for i in range(half)]
            toc_table = Table(toc_rows,colWidths=[252,252])
            toc_table.setStyle(TableStyle([('VALIGN',(0,0),(-1,-1),'TOP'),('LEFTPADDING',(0,0),(-1,-1),0),('RIGHTPADDING',(0,0),(-1,-1),14),('TOPPADDING',(0,0),(-1,-1),2),('BOTTOMPADDING',(0,0),(-1,-1),5)]))
            story.append(toc_table)
            story.append(PageBreak())
        q=para(html.escape(block['text']), 'ReportH1' if block['level']==1 else 'ReportH2')
        if block['level']==1:
            q.report_heading=(block['text'],0,f'section-{heading_number}');heading_number+=1
        story.append(q)
    elif kind=='paragraph': story.append(para(block['text']))
    elif kind=='callout':
        t=Table([[para(block['text'])]],colWidths=[504])
        t.setStyle(TableStyle([('BACKGROUND',(0,0),(-1,-1),colors.HexColor('#eef3f7')),('LINEBEFORE',(0,0),(0,-1),2,colors.HexColor('#436b88')),('LEFTPADDING',(0,0),(-1,-1),14),('RIGHTPADDING',(0,0),(-1,-1),14),('TOPPADDING',(0,0),(-1,-1),12),('BOTTOMPADDING',(0,0),(-1,-1),6)]))
        story.extend([Spacer(1,6),t,Spacer(1,15)])
    elif kind=='table':
        story.append(CondPageBreak(100))
        story.append(para(html.escape(block['caption']),'CaptionReport'))
        n=len(block['headers'])
        if n==2:widths=[150,354] if block['caption'].startswith('Términos') else [365,139]
        elif n==3:widths=[130,180,194] if 'escenarios' in block['caption'].lower() else [135,150,219]
        elif n==4:widths=[178,74,178,74]
        else:widths=[504/n]*n
        rows=[[para(html.escape(x),'CellHeader') for x in block['headers']]]+[[para(html.escape(x),'CellReport') for x in row] for row in block['rows']]
        t=Table(rows,colWidths=widths,repeatRows=1,hAlign='LEFT')
        settings=[('GRID',(0,0),(-1,-1),.5,colors.HexColor('#d9d9d9')),('BACKGROUND',(0,0),(-1,0),colors.HexColor('#e7edf2')),('VALIGN',(0,0),(-1,-1),'MIDDLE'),('LEFTPADDING',(0,0),(-1,-1),8),('RIGHTPADDING',(0,0),(-1,-1),8),('TOPPADDING',(0,0),(-1,-1),8),('BOTTOMPADDING',(0,0),(-1,-1),8)]
        if block['caption'].startswith('Términos'):
            settings.extend([('TOPPADDING',(0,0),(-1,-1),5),('BOTTOMPADDING',(0,0),(-1,-1),5)])
        for i in range(2,len(rows),2):settings.append(('BACKGROUND',(0,i),(-1,i),colors.HexColor('#f7f9fa')))
        if n==4:
            # Values use a compact column and centered alignment.
            for row in rows:
                for j in (1,3):row[j].style=ParagraphStyle(name='Centered',parent=row[j].style,alignment=1)
        t.setStyle(TableStyle(settings));story.append(t)
        if block.get('note'):story.append(para(block['note'],'NoteReport'))
        elif not block['caption'].startswith('Términos'):story.append(Spacer(1,14))
    elif kind=='figure':
        story.append(CondPageBreak(145))
        story.append(para(html.escape(block['caption']),'CaptionReport'));story.append(BarChart(block['values']));story.append(para(block['note'],'NoteReport'))
    else:raise RuntimeError(kind)

story.append(PageBreak())
rhead=para('Referencias','ReportH1');rhead.report_heading=('Referencias',0,'references');story.append(rhead)
story.append(para('Referencias en APA 7. Las fechas de recuperación identifican consultas a contenido dinámico. Se utiliza s. f. cuando no hay fecha de publicación visible.','NoteReport'))
for ref in report['references']:
    url=html.escape(ref['url'])
    story.append(para(f'<a name="ref-{ref["key"]}"/>{ref["text"]} <a href="{url}">{url}</a>','ReferenceReport'))

def page_footer(canvas,doc):
    canvas.saveState()
    canvas.setFont('Arial',8.5);canvas.setFillColor(colors.HexColor('#4b5563'))
    canvas.drawString(54,30,'RegistroCiberVE | Diagnóstico nacional 2026')
    canvas.drawRightString(558,30,str(doc.page))
    if doc.page>1:
        canvas.setFont('Arial',8);canvas.drawString(54,763,'Estado de la ciberseguridad en Venezuela')
    canvas.restoreState()

doc=ReportDoc(str(OUTPUT),pagesize=letter,rightMargin=54,leftMargin=54,topMargin=51,bottomMargin=51,title=report['title'],author='Preparado para RegistroCiberVE',subject=report['subtitle'])
doc.build(story,onFirstPage=page_footer,onLaterPages=page_footer)
reader=PdfReader(OUTPUT)
text='\n'.join(p.extract_text() or '' for p in reader.pages)
(PROJECT/'tmp/pdfs/informe-texto-qa.txt').parent.mkdir(parents=True,exist_ok=True)
(PROJECT/'tmp/pdfs/informe-texto-qa.txt').write_text(text)
print(json.dumps({'output':str(OUTPUT),'pages':len(reader.pages),'characters':len(text),'references':len(report['references'])}))
