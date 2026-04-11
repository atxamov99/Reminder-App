import { useState } from 'react';
import Modal from '../ui/Modal';
import ReminderForm from './ReminderForm';
import useReminderStore from '../../store/reminderStore';
import toast from 'react-hot-toast';

export default function ReminderModal({ isOpen, onClose, editData }) {
  const [loading, setLoading] = useState(false);
  const { addReminder, editReminder } = useReminderStore();

  const handleSubmit = async (data) => {
    setLoading(true);
    try {
      if (editData) {
        await editReminder(editData._id, data);
        toast.success('Eslatma yangilandi');
      } else {
        await addReminder(data);
        toast.success("Eslatma qo'shildi");
      }
      onClose();
    } catch (err) {
      toast.error('Xatolik yuz berdi');
    } finally {
      setLoading(false);
    }
  };

  return (
    <Modal
      isOpen={isOpen}
      onClose={onClose}
      title={editData ? "Eslatmani tahrirlash" : "Yangi eslatma"}
    >
      <ReminderForm
        initialData={editData}
        onSubmit={handleSubmit}
        onClose={onClose}
        loading={loading}
      />
    </Modal>
  );
}
