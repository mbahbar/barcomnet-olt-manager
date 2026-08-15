<template>
  <div class="bg-white rounded-lg shadow-sm border border-gray-200 p-6 min-h-screen">
    
    <!-- Top Filter Bar -->
    <div class="flex items-center justify-between border border-gray-200 p-3 rounded-lg mb-4">
      <div class="flex space-x-4 flex-1">
        <div class="flex items-center space-x-2">
          <label class="text-sm text-gray-500 font-medium">OLT :</label>
          <select class="border border-gray-300 rounded px-3 py-1.5 text-sm focus:outline-none focus:ring-1 focus:ring-emerald-500 min-w-[140px]">
            <option>OLT Bonangan</option>
          </select>
        </div>
        
        <div class="flex items-center space-x-2">
          <label class="text-sm text-gray-500 font-medium">Slot :</label>
          <select class="border border-gray-300 rounded px-3 py-1.5 text-sm focus:outline-none focus:ring-1 focus:ring-emerald-500 min-w-[140px]">
            <option>Choose Slot</option>
            <option>Slot GTGH-1</option>
          </select>
        </div>

        <div class="flex items-center space-x-2">
          <label class="text-sm text-gray-500 font-medium">Port :</label>
          <select class="border border-gray-300 rounded px-3 py-1.5 text-sm focus:outline-none focus:ring-1 focus:ring-emerald-500 min-w-[140px]">
            <option>Choose Port</option>
            <option>Port 11</option>
          </select>
        </div>
      </div>
      
      <div class="flex items-center space-x-2">
        <button class="bg-emerald-500 hover:bg-emerald-600 text-white px-4 py-1.5 rounded text-sm font-medium">Settings</button>
        <button class="bg-emerald-500 hover:bg-emerald-600 text-white px-4 py-1.5 rounded text-sm font-medium flex items-center space-x-2">
          <RefreshCw class="w-4 h-4" />
          <span>Synchronize ODC</span>
        </button>
      </div>
    </div>

    <!-- Secondary Toolbar -->
    <div class="flex items-center justify-between mb-4">
      <button class="text-emerald-500 border border-emerald-500 hover:bg-emerald-50 px-4 py-1.5 rounded text-sm font-medium flex items-center space-x-2">
        <FilterX class="w-4 h-4" />
        <span>Clear</span>
      </button>
      
      <div class="relative">
        <div class="absolute inset-y-0 left-0 pl-3 flex items-center pointer-events-none">
          <Search class="h-4 w-4 text-gray-400" />
        </div>
        <input type="text" class="block w-full pl-10 pr-3 py-1.5 border border-gray-300 rounded-md leading-5 bg-white placeholder-gray-500 focus:outline-none focus:placeholder-gray-400 focus:ring-1 focus:ring-emerald-500 focus:border-emerald-500 sm:text-sm" placeholder="Keyword Search">
      </div>
    </div>

    <!-- Table -->
    <div class="overflow-x-auto border border-gray-200 rounded-lg">
      <table class="min-w-full divide-y divide-gray-200">
        <thead class="bg-gray-50">
          <tr>
            <th scope="col" class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              <div class="flex items-center justify-between">
                <span>Onu Index</span>
                <Filter class="w-3 h-3 text-gray-400" />
              </div>
            </th>
            <th scope="col" class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              <div class="flex items-center justify-between">
                <span>Onu Name</span>
                <Filter class="w-3 h-3 text-gray-400" />
              </div>
            </th>
            <th scope="col" class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              <div class="flex items-center justify-between">
                <span>Status</span>
                <Filter class="w-3 h-3 text-gray-400" />
              </div>
            </th>
            <th scope="col" class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              <div class="flex items-center justify-between">
                <span>Rx ONU ↑↓</span>
                <Filter class="w-3 h-3 text-gray-400" />
              </div>
            </th>
            <th scope="col" class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              <div class="flex items-center justify-between">
                <span>Rx OLT ↑↓</span>
                <Filter class="w-3 h-3 text-gray-400" />
              </div>
            </th>
            <th scope="col" class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              Online Duration
            </th>
            <th scope="col" class="px-6 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">
              <div class="flex items-center justify-between">
                <span>Serial Number</span>
                <Filter class="w-3 h-3 text-gray-400" />
              </div>
            </th>
            <th scope="col" class="px-6 py-3 text-right text-xs font-medium text-gray-500 uppercase tracking-wider">
              Action
            </th>
          </tr>
        </thead>
        <tbody class="bg-white divide-y divide-gray-200">
          <tr v-if="loading">
            <td colspan="8" class="px-6 py-10 text-center text-sm text-gray-500">
              Loading data...
            </td>
          </tr>
          <tr v-else-if="activeOnus.length === 0">
            <td colspan="8" class="px-6 py-10 text-center text-sm text-gray-500">
              No ONU found.<br>Please check your OLT, Slot, and Port selection.
            </td>
          </tr>
          <tr v-for="onu in activeOnus" :key="onu.onuIndex" class="hover:bg-gray-50 transition-colors cursor-pointer">
            <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-600 font-medium">{{ onu.onuIndex }}</td>
            <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-600">{{ onu.onuName }}</td>
            <td class="px-6 py-4 whitespace-nowrap">
              <span v-if="onu.status === 'working'" class="px-2 inline-flex text-xs leading-5 font-semibold rounded bg-green-100 text-green-700">working</span>
              <span v-else class="px-2 inline-flex text-xs leading-5 font-semibold rounded bg-orange-100 text-orange-700">{{ onu.status }}</span>
            </td>
            <td class="px-6 py-4 whitespace-nowrap text-sm" :class="getRxColor(onu.rxOnu)">{{ onu.rxOnu || '-' }}</td>
            <td class="px-6 py-4 whitespace-nowrap text-sm" :class="getRxColor(onu.rxOlt)">{{ onu.rxOlt || '-' }}</td>
            <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-600">{{ onu.onlineDuration || '-' }}</td>
            <td class="px-6 py-4 whitespace-nowrap text-sm text-gray-600">{{ onu.serialNumber || 'ZTEG0000000' }}</td>
            <td class="px-6 py-4 whitespace-nowrap text-sm text-right space-x-2">
              <button @click="openEditModal(onu)" class="text-blue-600 hover:text-blue-900 px-2 py-1 border border-blue-600 rounded hover:bg-blue-50">Edit</button>
              <button @click="deleteOnu(onu.onuIndex)" class="text-red-600 hover:text-red-900 px-2 py-1 border border-red-600 rounded hover:bg-red-50">Hapus</button>
            </td>
          </tr>
        </tbody>
      </table>
    </div>

    <!-- Modals -->
    <!-- Edit ONU Modal -->
    <div v-if="showEditModal" class="fixed z-10 inset-0 overflow-y-auto" aria-labelledby="modal-title" role="dialog" aria-modal="true">
      <div class="flex items-end justify-center min-h-screen pt-4 px-4 pb-20 text-center sm:block sm:p-0">
        <div class="fixed inset-0 bg-gray-500 bg-opacity-75 transition-opacity" @click="closeEditModal"></div>
        <span class="hidden sm:inline-block sm:align-middle sm:h-screen" aria-hidden="true">&#8203;</span>
        <div class="inline-block align-bottom bg-white rounded-lg text-left overflow-hidden shadow-xl transform transition-all sm:my-8 sm:align-middle sm:max-w-lg sm:w-full">
          <div class="bg-white px-4 pt-5 pb-4 sm:p-6 sm:pb-4">
            <h3 class="text-lg leading-6 font-medium text-gray-900 mb-4">Edit Profil ONU: {{ selectedOnu?.onuIndex }}</h3>
            
            <form @submit.prevent="submitEdit">
              <div class="space-y-4">
                <div>
                  <label class="block text-sm font-medium text-gray-700">TCONT Profile</label>
                  <input type="text" v-model="editForm.tcont" required class="mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-emerald-500 focus:border-emerald-500 sm:text-sm" placeholder="Misal: ZETSET-1G-DOWN">
                </div>
                <div>
                  <label class="block text-sm font-medium text-gray-700">VLAN ID</label>
                  <input type="number" v-model="editForm.vlan" required class="mt-1 block w-full border border-gray-300 rounded-md shadow-sm py-2 px-3 focus:outline-none focus:ring-emerald-500 focus:border-emerald-500 sm:text-sm" placeholder="Misal: 100">
                </div>
              </div>
            </form>
          </div>
          <div class="bg-gray-50 px-4 py-3 sm:px-6 flex justify-end space-x-3">
            <button type="button" @click="closeEditModal" class="inline-flex justify-center rounded-md border border-gray-300 shadow-sm px-4 py-2 bg-white text-base font-medium text-gray-700 hover:bg-gray-50 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-indigo-500 sm:text-sm">
              Batal
            </button>
            <button type="button" @click="submitEdit" :disabled="isSubmitting" class="inline-flex justify-center rounded-md border border-transparent shadow-sm px-4 py-2 bg-emerald-600 text-base font-medium text-white hover:bg-emerald-700 focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-emerald-500 sm:text-sm disabled:opacity-50">
              {{ isSubmitting ? 'Menyimpan...' : 'Simpan Perubahan' }}
            </button>
          </div>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup>
import { ref, onMounted } from 'vue'
import axios from 'axios'
import { FilterX, Search, Filter, RefreshCw } from 'lucide-vue-next'

const activeOnus = ref([])
const loading = ref(false)
const showEditModal = ref(false)
const selectedOnu = ref(null)
const isSubmitting = ref(false)
const editForm = ref({ tcont: '', vlan: '' })

const getRxColor = (val) => {
  if (!val) return 'text-gray-400'
  const num = parseFloat(val)
  if (num < -25) return 'text-red-500' // example logic
  if (num > -10) return 'text-yellow-500'
  return 'text-green-500'
}

const fetchActiveOnus = async () => {
  loading.value = true
  try {
    const res = await axios.get('http://localhost:3000/api/olt/active-onu')
    if (res.data.success) {
      activeOnus.value = res.data.data.map(onu => ({
        ...onu,
        // Mock data for new UI layout since backend currently doesn't provide these:
        onuName: 'User ' + onu.onuIndex.split(':')[1],
        rxOnu: (Math.random() * -10 - 15).toFixed(3), // Random between -15 and -25
        rxOlt: (Math.random() * -10 - 18).toFixed(3),
        onlineDuration: Math.floor(Math.random() * 100) + 'h ' + Math.floor(Math.random() * 60) + 'm',
        serialNumber: 'ZTEGC' + Math.floor(Math.random() * 999999)
      }))
    }
  } catch (err) {
    console.error(err)
  } finally {
    loading.value = false
  }
}

const deleteOnu = async (index) => {
  if(!confirm(`Yakin hapus ${index}?`)) return
  try {
    const res = await axios.delete('http://localhost:3000/api/olt/onu', { data: { onuIndex: index } })
    if(res.data.success) fetchActiveOnus()
  } catch (err) {
    alert(err.response?.data?.message || 'Error deleting ONU')
  }
}

const openEditModal = (onu) => {
  selectedOnu.value = onu
  editForm.value = { tcont: '', vlan: '' }
  showEditModal.value = true
}

const closeEditModal = () => {
  showEditModal.value = false
  selectedOnu.value = null
}

const submitEdit = async () => {
  if(!editForm.value.tcont || !editForm.value.vlan) return alert('TCONT dan VLAN wajib diisi!');
  
  isSubmitting.value = true;
  
  try {
    const response = await axios.put('http://localhost:3000/api/olt/onu', {
      onuIndex: selectedOnu.value.onuIndex,
      tcont: editForm.value.tcont,
      vlan: editForm.value.vlan
    });
    
    if(response.data.success) {
      alert(`Berhasil mengupdate profil ONU ${selectedOnu.value.onuIndex}!`);
      showEditModal.value = false;
      fetchActiveOnus();
    } else {
      alert(`Gagal mengupdate: ${response.data.message || 'Unknown error'}`);
    }
  } catch (error) {
    alert(`Gagal memproses update ke server.`);
    console.error(error);
  } finally {
    isSubmitting.value = false;
  }
}

onMounted(() => {
  fetchActiveOnus()
})
</script>
