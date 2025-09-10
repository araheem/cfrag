<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>RAG - AI ChatBot</title>
  <script src="https://cdn.jsdelivr.net/npm/alpinejs@3.x.x/dist/cdn.min.js" defer></script>
  <script src="chat.js" defer></script>
  <link href="https://cdn.jsdelivr.net/npm/tailwindcss@2.2.19/dist/tailwind.min.css" rel="stylesheet" />
</head>
<body class="bg-gray-100 h-screen flex flex-col">
  <cfinclude template="/cfml/_nav.cfm" />
  <div class="container mx-auto max-w-3xl p-4 flex flex-col flex-grow">
    <h1 class="text-2xl font-bold mb-2">RAG ChatBot</h1>
    <p class="text-sm text-gray-600 mb-4">Tip: Press Enter to send, Shift+Enter for a new line.</p>

    <div id="chatWindow" class="flex-1 bg-white p-4 border rounded overflow-y-auto space-y-4"></div>

    <div class="mt-4 flex items-start gap-2">
      <textarea id="userInput" rows="2" placeholder="Ask about topics in your uploaded files and scraped sites..." class="flex-1 border rounded px-4 py-2 focus:outline-none"></textarea>
      <div class="flex flex-col gap-2">
        <button id="sendBtn" onclick="sendMessage()" class="bg-blue-600 text-white px-4 py-2 rounded hover:bg-blue-700">Send</button>
        <button id="clearBtn" type="button" class="bg-gray-200 text-gray-800 px-4 py-2 rounded hover:bg-gray-300">Clear</button>
      </div>
    </div>

    <!-- Admin upload section -->
    <div class="mt-8">
      <h2 class="text-lg font-semibold mb-2">Upload New Catalog (Admin)</h2>
      <form action="/cfml/upload.cfm" method="post" enctype="multipart/form-data" class="flex items-center space-x-4">
        <input type="file" name="catalogFile" accept=".pdf,.doc,.docx" class="border px-4 py-2 rounded w-full" required />
        <button type="submit" class="bg-green-600 text-white px-4 py-2 rounded hover:bg-green-700">Upload</button>
      </form>
      <p class="mt-2 text-sm">
        <a href="/cfml/dashboard.cfm" class="text-blue-600 underline">View Upload Dashboard</a>
      </p>
    </div>
  </div>
</body>
</html>
