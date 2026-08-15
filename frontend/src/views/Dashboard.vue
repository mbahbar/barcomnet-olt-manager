<template>
  <div>
    <h1 class="text-2xl font-semibold mb-4">Dashboard</h1>
    <div class="grid grid-cols-4 gap-4 mb-6">
      <div class="bg-white p-4 rounded-lg shadow border">
        <h3 class="text-sm text-gray-500">Waiting Configure</h3>
        <p class="text-3xl font-bold text-blue-600">2</p>
      </div>
      <div class="bg-white p-4 rounded-lg shadow border">
        <h3 class="text-sm text-gray-500">Online</h3>
        <p class="text-3xl font-bold text-green-500">1651</p>
      </div>
      <div class="bg-white p-4 rounded-lg shadow border">
        <h3 class="text-sm text-gray-500">Offline</h3>
        <p class="text-3xl font-bold text-red-500">667</p>
      </div>
      <div class="bg-white p-4 rounded-lg shadow border">
        <h3 class="text-sm text-gray-500">Issue</h3>
        <p class="text-3xl font-bold text-orange-500">121</p>
      </div>
    </div>
    
    <div class="grid grid-cols-2 gap-6">
      <div class="bg-white rounded-lg shadow border">
        <div class="px-4 py-3 border-b font-medium text-gray-800">Optical Line Termination</div>
        <div class="divide-y">
          <div class="p-4 flex items-center justify-between cursor-pointer hover:bg-gray-50">
            <div class="flex items-center space-x-3">
              <div class="w-8 h-8 rounded-full bg-blue-100 text-blue-600 flex items-center justify-center font-bold text-xs">O</div>
              <div>
                <h4 class="text-sm font-medium">OLT Bonangan</h4>
                <p class="text-xs text-gray-500">136.1.1.100</p>
              </div>
            </div>
          </div>
        </div>
      </div>
      <div class="bg-white rounded-lg shadow border">
        <div class="px-4 py-3 border-b font-medium text-gray-800">Unconfig</div>
        <div class="divide-y">
          <!-- TODO: Load unconfigured list -->
          <div class="p-4 flex items-center justify-between cursor-pointer hover:bg-gray-50">
             <div class="flex items-center space-x-3">
              <div class="w-8 h-8 rounded-full bg-orange-100 text-orange-600 flex items-center justify-center font-bold text-xs">ONU</div>
              <div>
                <h4 class="text-sm font-medium">gpon-onu_1/1/1:1</h4>
                <p class="text-xs text-gray-500">SN ZTEGC895A161</p>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
// Nanti akan kita sambungkan dengan API
</script>
