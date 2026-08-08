<script setup lang="ts">
withDefaults(
  defineProps<{
    variant?: 'primary' | 'gold' | 'ghost' | 'danger'
    type?: 'button' | 'submit'
    disabled?: boolean
  }>(),
  { variant: 'primary', type: 'button', disabled: false }
)

defineEmits<{ click: [MouseEvent] }>()
</script>

<template>
  <button
    :type="type"
    :disabled="disabled"
    class="btn"
    :class="[
      variant === 'primary' && 'btn-primary',
      variant === 'gold' && 'btn-gold',
      variant === 'ghost' && 'btn-ghost',
      variant === 'danger' && 'btn-danger',
    ]"
    @click="$emit('click', $event)"
  >
    <slot />
  </button>
</template>
