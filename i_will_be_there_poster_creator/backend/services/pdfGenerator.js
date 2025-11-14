const puppeteer = require('puppeteer');

async function generatePdfFromPosterData(posterData) {
  const browser = await puppeteer.launch({ args: ['--no-sandbox', '--disable-setuid-sandbox'] });
  const page = await browser.newPage();

  // Create a simple HTML page from the poster data
  const htmlContent = `
    <html>
      <head>
        <script src="https://cdnjs.cloudflare.com/ajax/libs/fabric.js/5.3.0/fabric.min.js"></script>
        <style>
          body, html { margin: 0; padding: 0; }
          .container { width: ${posterData.width || 600}px; height: ${posterData.height || 800}px; }
        </style>
      </head>
      <body>
        <div class="container">
          <canvas id="canvas"></canvas>
        </div>
        <script>
          const canvas = new fabric.Canvas('canvas', {
            width: ${posterData.width || 600},
            height: ${posterData.height || 800}
          });
          const data = ${JSON.stringify(posterData)};
          canvas.loadFromJSON(data, canvas.renderAll.bind(canvas));
        </script>
      </body>
    </html>
  `;

  await page.setContent(htmlContent, { waitUntil: 'networkidle0' });

  const pdfBuffer = await page.pdf({
    width: `${posterData.width || 600}px`,
    height: `${posterData.height || 800}px`,
    printBackground: true,
  });

  await browser.close();
  return pdfBuffer;
}

module.exports = { generatePdfFromPosterData };
