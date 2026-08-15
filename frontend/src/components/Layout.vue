<template>
  <div class="min-h-screen bg-gray-50 flex flex-col">
    <!-- Top Header -->
    <header class="bg-white shadow-sm border-b">
      <div class="max-w-screen-2xl mx-auto px-4 sm:px-6 lg:px-8">
        <div class="flex justify-between h-14">
          <div class="flex items-center">
            <span class="text-gray-700 font-bold text-sm tracking-wide">OLT MANAGEMENT</span>
          </div>
          <div class="flex items-center space-x-4">
            <Bell class="w-5 h-5 text-gray-500" />
            <div class="flex items-center space-x-2">
              <div class="w-8 h-8 rounded-full bg-blue-100 flex items-center justify-center overflow-hidden">
                <img src="https://ui-avatars.com/api/?name=Admin&background=random" alt="Admin" />
              </div>
            </div>
          </div>
        </div>
      </div>
    </header>

    <!-- Navigation Menu (Dark Blue) -->
    <nav class="bg-[#0f172a] text-gray-300 shadow">
      <div class="max-w-screen-2xl mx-auto px-4 sm:px-6 lg:px-8">
        <div class="flex h-12 items-center space-x-1">
          <router-link to="/" class="px-4 py-2 text-sm font-medium rounded-md flex items-center space-x-2 hover:bg-gray-800 hover:text-white" active-class="bg-gray-800 text-white">
            <LayoutDashboard class="w-4 h-4" />
            <span>Dashboard</span>
          </router-link>
          
          <router-link to="/onu" class="px-4 py-2 text-sm font-medium rounded-md flex items-center space-x-2 hover:bg-gray-800 hover:text-white" active-class="bg-gray-800 text-white">
            <Server class="w-4 h-4" />
            <span>ONU Management</span>
          </router-link>
          
          <router-link to="/users" class="px-4 py-2 text-sm font-medium rounded-md flex items-center space-x-2 hover:bg-gray-800 hover:text-white" active-class="bg-gray-800 text-white">
            <Users class="w-4 h-4" />
            <span>User List</span>
          </router-link>
        </div>
      </div>
    </nav>

    <!-- Main Content -->
    <main class="flex-1 max-w-screen-2xl w-full mx-auto px-4 sm:px-6 lg:px-8 py-6">
      <router-view />
    </main>
  </div>
</template>

<script setup>
import { LayoutDashboard, Server, Users, Bell } from 'lucide-vue-next'
</script>
