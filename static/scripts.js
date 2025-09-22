async function sendText(event) {
      event.preventDefault();
      const form = document.getElementById("textForm");
      const formData = new FormData(form);
      const response = await fetch("/", {
        method: "POST",
        body: formData
      });

      const data = await response.json();
      const resultDiv = document.getElementById("result");
      resultDiv.innerHTML = `
        <p class="information_text_download">Файл подписи <br>сгенерирован</p>
        <a href="${data.html_url}" download>
      <button type="button">Скачать</button>
    </a>`;
    }