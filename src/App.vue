<template>
  <el-config-provider namespace="el">
    <router-view />
  </el-config-provider>
</template>

<script setup lang="ts">
/**
 * Ensures element-plus components use the dark theme if wanted
 * Though our CSS enforces dark mode colors and background.
 */
// Uncomment if using dark theme dynamically
// const isDark = useDark() 
</script>

<style>
/* Global overrides to ensure dark theme text colors are consistent */
html.dark {
  color-scheme: dark;
}
</style>
