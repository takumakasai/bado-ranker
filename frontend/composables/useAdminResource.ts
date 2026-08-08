import type { Ref } from 'vue'

/**
 * /admin/:resource に対する標準CRUDをまとめた共通コンポーザブル。
 * players / pairs / quests / badges / matches の管理画面で使い回す。
 */
export function useAdminResource<T extends { id: number }>(resource: string) {
  const api = useApi()
  const items = ref<T[]>([]) as Ref<T[]>
  const loading = ref(false)

  async function fetchAll() {
    loading.value = true
    try {
      const { data } = await api.get<T[]>(`/admin/${resource}`)
      items.value = data
    } finally {
      loading.value = false
    }
  }

  async function create(payload: Partial<T>) {
    const { data } = await api.post<T>(`/admin/${resource}`, payload)
    items.value.push(data)
    return data
  }

  async function update(id: number, payload: Partial<T>) {
    const { data } = await api.patch<T>(`/admin/${resource}/${id}`, payload)
    const idx = items.value.findIndex((i) => i.id === id)
    if (idx >= 0) items.value[idx] = data
    return data
  }

  async function remove(id: number) {
    await api.delete(`/admin/${resource}/${id}`)
    items.value = items.value.filter((i) => i.id !== id)
  }

  return { items, loading, fetchAll, create, update, remove }
}
