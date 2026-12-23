import { useState, useEffect, useMemo, useRef } from 'react';
import axios from 'axios';
import './App.css';

const API = `${import.meta.env.VITE_API_URL || "http://localhost:8080"}/api`;

const DAYS = [
  { id: 2, label: 'Thứ 2' },
  { id: 3, label: 'Thứ 3' },
  { id: 4, label: 'Thứ 4' },
  { id: 5, label: 'Thứ 5' },
  { id: 6, label: 'Thứ 6' },
  { id: 7, label: 'Thứ 7' },
];

const PERIOD_HOURS = {
  1: '06:45',
  2: '07:40',
  3: '08:40',
  4: '09:40',
  5: '10:35',
  6: '13:00',
  7: '13:55',
  8: '14:55',
  9: '15:55',
  10: '16:50',
  11: '18:15',
  12: '19:10',
};

const PERIODS = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];

/* Bộ Icon SVG tối giản chuẩn Enterprise */
const Icon = ({ name, size = 18 }) => {
  const props = {
    width: size,
    height: size,
    viewBox: '0 0 24 24',
    fill: 'none',
    stroke: 'currentColor',
    strokeWidth: '2',
    strokeLinecap: 'round',
    strokeLinejoin: 'round',
  };
  switch (name) {
    case 'book':
      return <svg {...props}><path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20"/><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z"/></svg>;
    case 'calendar':
      return <svg {...props}><rect x="3" y="4" width="18" height="18" rx="2" ry="2"/><line x1="16" y1="2" x2="16" y2="6"/><line x1="8" y1="2" x2="8" y2="6"/><line x1="3" y1="10" x2="21" y2="10"/></svg>;
    case 'award':
      return <svg {...props}><circle cx="12" cy="8" r="7"/><polyline points="8.21 13.89 7 23 12 20 17 23 15.79 13.88"/></svg>;
    case 'edit':
      return <svg {...props}><path d="M11 4H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2v-7"/><path d="M18.5 2.5a2.121 2.121 0 0 1 3 3L12 15l-4 1 1-4 9.5-9.5z"/></svg>;
    case 'layers':
      return <svg {...props}><polygon points="12 2 2 7 12 12 22 7 12 2"/><polyline points="2 17 12 22 22 17"/><polyline points="2 12 12 17 22 12"/></svg>;
    case 'credit-card':
      return <svg {...props}><rect x="1" y="4" width="22" height="16" rx="2" ry="2"/><line x1="1" y1="10" x2="23" y2="10"/></svg>;
    case 'shield':
      return <svg {...props}><path d="M12 22s8-4 8-10V5l-8-3-8 3v7c0 6 8 10 8 10z"/></svg>;
    case 'lock':
      return <svg {...props}><rect x="3" y="11" width="18" height="11" rx="2" ry="2"/><path d="M7 11V7a5 5 0 0 1 10 0v4"/></svg>;
    case 'logout':
      return <svg {...props}><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4"/><polyline points="16 17 21 12 16 7"/><line x1="21" y1="12" x2="9" y2="12"/></svg>;
    case 'refresh':
      return <svg {...props}><polyline points="23 4 23 10 17 10"/><path d="M20.49 15a9 9 0 1 1-2.12-9.36L23 10"/></svg>;
    case 'bot':
      return <svg {...props}><rect x="3" y="11" width="18" height="10" rx="2"/><circle cx="12" cy="5" r="2"/><path d="M12 7v4"/><line x1="8" y1="16" x2="8" y2="16"/><line x1="16" y1="16" x2="16" y2="16"/></svg>;
    case 'printer':
      return <svg {...props}><polyline points="6 9 6 2 18 2 18 9"/><path d="M6 18H4a2 2 0 0 1-2-2v-5a2 2 0 0 1 2-2h16a2 2 0 0 1 2 2v5a2 2 0 0 1-2 2h-2"/><rect x="6" y="14" width="12" height="8"/></svg>;
    case 'check':
      return <svg {...props}><polyline points="20 6 9 17 4 12"/></svg>;
    case 'alert':
      return <svg {...props}><circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/></svg>;
    default:
      return null;
  }
};

const evaluateIctuScore = (score10) => {
  const s = Number(score10 || 0);
  if (s >= 8.5) return { letter: 'A', gpa: '4.0', rank: 'Xuất Sắc' };
  if (s >= 8.0) return { letter: 'B+', gpa: '3.5', rank: 'Giỏi' };
  if (s >= 7.0) return { letter: 'B', gpa: '3.0', rank: 'Khá' };
  if (s >= 6.5) return { letter: 'C+', gpa: '2.5', rank: 'Trung Bình Khá' };
  if (s >= 5.5) return { letter: 'C', gpa: '2.0', rank: 'Trung Bình' };
  if (s >= 5.0) return { letter: 'D+', gpa: '1.5', rank: 'Trung Bình Yếu' };
  if (s >= 4.0) return { letter: 'D', gpa: '1.0', rank: 'Đạt' };
  return { letter: 'F', gpa: '0.0', rank: 'Không Đạt' };
};

export default function App() {
  const [user, setUser] = useState(null);
  const [activeTab, setActiveTab] = useState('default');
  const [username, setUsername] = useState('DTC235200592');
  const [password, setPassword] = useState('123456');
  const [loading, setLoading] = useState(false);

  const [sections, setSections] = useState([]);
  const [enrollments, setEnrollments] = useState([]);
  const [activeEnrollments, setActiveEnrollments] = useState([]);
  const [tuition, setTuition] = useState({ totalCredits: 0, totalAmount: 0, status: 'UNPAID' });
  const [allTuitions, setAllTuitions] = useState([]);
  const [grades, setGrades] = useState([]);
  const [msg, setMsg] = useState(null);

  const [searchQuery, setSearchQuery] = useState('');
  const [statusFilter, setStatusFilter] = useState('ALL');
  const [gradeSearch, setGradeSearch] = useState('');

  const [gradeForm, setGradeForm] = useState({ enrollmentId: '', cc: 9.0, lms: 8.5, th: 8.0, thi: 8.5 });
  const [sectionForm, setSectionForm] = useState({
    sectionCode: 'INT1406_K22A_D1',
    courseId: 1,
    maxSeats: 50,
    roomId: 1,
    dayOfWeek: 7,
    startPeriod: 1,
    endPeriod: 5,
  });

  const [showPwdModal, setShowPwdModal] = useState(false);
  const [pwdForm, setPwdForm] = useState({ oldPassword: '', newPassword: '' });

  const [chatOpen, setChatOpen] = useState(false);
  const [chatLoading, setChatLoading] = useState(false);
  const [chatInput, setChatInput] = useState('');
  const [chatHistory, setChatHistory] = useState([
    {
      sender: 'bot',
      text: 'Xin chào! Tôi là Trợ Lý Ảo AI Đào Tạo ICTU. Bạn cần gợi ý môn học không trùng lịch, tra cứu TKB, tính thử điểm hay thống kê số liệu đào tạo?',
    },
  ]);

  const chatEndRef = useRef(null);

  useEffect(() => {
    chatEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [chatHistory, chatOpen]);

  useEffect(() => {
    if (!msg) return;
    const timer = setTimeout(() => setMsg(null), 4500);
    return () => clearTimeout(timer);
  }, [msg]);

  const authHeaders = (currentUser) => ({
    headers: { Authorization: `Bearer ${currentUser?.token}` },
  });

  const loadData = async (currentUser) => {
    if (!currentUser) return;
    setLoading(true);
    try {
      const cfg = authHeaders(currentUser);
      const [secRes, gradeRes] = await Promise.all([
        axios.get(`${API}/sections`, cfg),
        axios.get(`${API}/grades`, cfg),
      ]);
      setSections(secRes.data || []);
      setGrades(gradeRes.data || []);

      if (currentUser.studentId) {
        const [enrRes, tuiRes] = await Promise.all([
          axios.get(`${API}/students/${currentUser.studentId}/enrollments`, cfg),
          axios.get(`${API}/students/${currentUser.studentId}/tuition`, cfg),
        ]);
        setEnrollments((enrRes.data || []).filter((e) => !e.status || e.status === 'REGISTERED'));
        setTuition(tuiRes.data || { totalCredits: 0, totalAmount: 0, status: 'UNPAID' });
      }

      if (currentUser.role === 'ROLE_LECTURER') {
        const actEnrRes = await axios.get(`${API}/enrollments/active`, cfg);
        const list = actEnrRes.data || [];
        setActiveEnrollments(list);
        if (list.length > 0) {
          setGradeForm((prev) => ({
            ...prev,
            enrollmentId: list.some((item) => item.id === prev.enrollmentId) ? prev.enrollmentId : list[0].id,
          }));
        }
      }

      if (currentUser.role === 'ROLE_ADMIN' || currentUser.role === 'ROLE_ACADEMIC') {
        const allTuiRes = await axios.get(`${API}/admin/tuitions`, cfg);
        setAllTuitions(allTuiRes.data || []);
      }
    } catch (err) {
      setMsg({ type: 'error', text: 'Không thể kết nối máy chủ Backend. Vui lòng thử lại sau.' });
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    if (user) {
      setGradeForm((prev) => ({ ...prev, enrollmentId: '' }));
      setGradeSearch('');
      if (user.role === 'ROLE_STUDENT') setActiveTab('register');
      else if (user.role === 'ROLE_LECTURER') setActiveTab('grading');
      else setActiveTab('admin-sections');
      loadData(user);
    }
  }, [user]);

  const handleLogin = async (e) => {
    e.preventDefault();
    setLoading(true);
    try {
      const res = await axios.post(`${API}/auth/login`, { username, password });
      setUser(res.data);
      setMsg(null);
    } catch (err) {
      setMsg({ type: 'error', text: err.response?.data?.error || 'Sai thông tin đăng nhập!' });
    } finally {
      setLoading(false);
    }
  };

  const handleChangePassword = async (e) => {
    e.preventDefault();
    try {
      const res = await axios.post(`${API}/auth/change-password`, {
        username: user.username,
        oldPassword: pwdForm.oldPassword,
        newPassword: pwdForm.newPassword,
      });
      setMsg({ type: 'success', text: res.data.message });
      setShowPwdModal(false);
      setPwdForm({ oldPassword: '', newPassword: '' });
    } catch (err) {
      setMsg({ type: 'error', text: err.response?.data?.error || 'Lỗi đổi mật khẩu!' });
    }
  };

  const handleAskChatbot = async (customText) => {
    const question = (customText || chatInput).trim();
    if (!question) return;
    setChatHistory((prev) => [...prev, { sender: 'user', text: question }]);
    if (!customText) setChatInput('');
    setChatLoading(true);

    try {
      const res = await axios.post(`${API}/chatbot/ask`, {
        message: question,
        studentId: user?.studentId || null,
        username: user?.username || null,
        role: user?.role || null,
      });
      setChatHistory((prev) => [...prev, { sender: 'bot', text: res.data.reply }]);
    } catch (err) {
      setChatHistory((prev) => [
        ...prev,
        { sender: 'bot', text: 'Dịch vụ AI Chatbot tạm thời gián đoạn. Vui lòng kiểm tra máy chủ Backend.' },
      ]);
    } finally {
      setChatLoading(false);
    }
  };

  const quickFillAccount = (u) => {
    setUsername(u);
    setPassword('123456');
    setMsg(null);
  };

  const handleRegister = async (sectionId) => {
    try {
      await axios.post(`${API}/registrations`, { studentId: user.studentId, sectionId }, authHeaders(user));
      setMsg({ type: 'success', text: 'Đăng ký tín chỉ thành công! Sĩ số và học phí đã được cập nhật.' });
      loadData(user);
    } catch (err) {
      setMsg({ type: 'error', text: err.response?.data?.error || 'Không thể đăng ký lớp học phần này!' });
    }
  };

  const handleDrop = async (enrollmentId) => {
    try {
      await axios.delete(`${API}/registrations/${enrollmentId}`, authHeaders(user));
      setMsg({ type: 'success', text: 'Đã hủy học phần và hoàn trả chỗ trống thành công.' });
      loadData(user);
    } catch (err) {
      setMsg({ type: 'error', text: err.response?.data?.error || 'Lỗi khi hủy học phần!' });
    }
  };

  const handleCalculateGrade = async (e) => {
    e.preventDefault();
    try {
      await axios.post(`${API}/grades/calculate`, gradeForm, authHeaders(user));
      setMsg({ type: 'success', text: 'Đã lưu điểm và quy đổi thang điểm 4 chuẩn quy chế ICTU!' });
      loadData(user);
    } catch (err) {
      setMsg({ type: 'error', text: err.response?.data?.error || 'Lỗi lưu điểm!' });
    }
  };

  const handleCreateSection = async (e) => {
    e.preventDefault();
    try {
      await axios.post(`${API}/admin/sections`, sectionForm, authHeaders(user));
      setMsg({ type: 'success', text: `Đã mở lớp ${sectionForm.sectionCode} và phân bổ phòng học thành công!` });
      loadData(user);
    } catch (err) {
      setMsg({ type: 'error', text: err.response?.data?.error || 'Lỗi mở lớp học phần!' });
    }
  };

  const handleConfirmPay = async (invoiceId) => {
    try {
      await axios.post(`${API}/admin/tuitions/${invoiceId}/pay`, {}, authHeaders(user));
      setMsg({ type: 'success', text: `Đã xác nhận thanh toán học phí cho hóa đơn #${invoiceId}!` });
      loadData(user);
    } catch (err) {
      setMsg({ type: 'error', text: err.response?.data?.error || 'Lỗi xác nhận học phí!' });
    }
  };

  const handleToggleLockGrade = async (gradeId) => {
    try {
      await axios.put(`${API}/admin/grades/${gradeId}/lock`, {}, authHeaders(user));
      setMsg({ type: 'success', text: 'Đã cập nhật trạng thái khóa sổ điểm!' });
      loadData(user);
    } catch (err) {
      setMsg({ type: 'error', text: err.response?.data?.error || 'Lỗi khóa bảng điểm!' });
    }
  };

  const uniqueCourses = useMemo(() => {
    const map = new Map();
    sections.forEach((s) => {
      if (s.course && !map.has(s.course.id)) {
        map.set(s.course.id, s.course);
      }
    });
    return Array.from(map.values());
  }, [sections]);

  const filteredSections = useMemo(() => {
    return sections.filter((sec) => {
      const matchText =
        sec.sectionCode?.toLowerCase().includes(searchQuery.toLowerCase()) ||
        sec.course?.name?.toLowerCase().includes(searchQuery.toLowerCase()) ||
        sec.course?.code?.toLowerCase().includes(searchQuery.toLowerCase());
      const matchStatus = statusFilter === 'ALL' || sec.status === statusFilter;
      return matchText && matchStatus;
    });
  }, [sections, searchQuery, statusFilter]);

  const filteredGrades = useMemo(() => {
    const base = user?.role === 'ROLE_STUDENT'
      ? grades.filter((g) => g.enrollment?.student?.id === user.studentId)
      : grades;
    if (!gradeSearch.trim()) return base;
    const q = gradeSearch.toLowerCase();
    return base.filter(
      (g) =>
        g.enrollment?.student?.studentCode?.toLowerCase().includes(q) ||
        g.enrollment?.section?.course?.name?.toLowerCase().includes(q)
    );
  }, [grades, user, gradeSearch]);

  const studentGpaStats = useMemo(() => {
    if (!user?.studentId) return { gpa4: '0.00', avg10: '0.0', rank: 'Chưa Xếp Loại', passedCredits: 0 };
    const myGrades = grades.filter((g) => g.enrollment?.student?.id === user.studentId);
    if (myGrades.length === 0) return { gpa4: '0.00', avg10: '0.0', rank: 'Chưa Có Điểm', passedCredits: 0 };

    let totalCredits = 0;
    let passedCredits = 0;
    let sum4 = 0;
    let sum10 = 0;
    myGrades.forEach((g) => {
      const cr = g.enrollment?.section?.course?.credits || 3;
      totalCredits += cr;
      if (Number(g.totalScore10 || 0) >= 4.0) passedCredits += cr;
      sum4 += Number(g.gpaPoint || 0) * cr;
      sum10 += Number(g.totalScore10 || 0) * cr;
    });
    const gpa4Num = totalCredits ? sum4 / totalCredits : 0;
    const rank =
      gpa4Num >= 3.6 ? 'Xuất Sắc' :
      gpa4Num >= 3.2 ? 'Giỏi' :
      gpa4Num >= 2.5 ? 'Khá' :
      gpa4Num >= 2.0 ? 'Trung Bình' : 'Yếu';

    return {
      gpa4: gpa4Num.toFixed(2),
      avg10: totalCredits ? (sum10 / totalCredits).toFixed(1) : '0.0',
      rank,
      passedCredits,
    };
  }, [grades, user]);

  const liveGradePreview = useMemo(() => {
    const raw =
      Number(gradeForm.cc || 0) * 0.05 +
      Number(gradeForm.lms || 0) * 0.15 +
      Number(gradeForm.th || 0) * 0.30 +
      Number(gradeForm.thi || 0) * 0.50;
    const score10 = raw.toFixed(1);
    return { score10, ...evaluateIctuScore(score10) };
  }, [gradeForm]);

  const getScheduleAt = (dayId, period) => {
    for (let idx = 0; idx < enrollments.length; idx++) {
      const enr = enrollments[idx];
      const schedules = enr.section?.schedules || [];
      for (const sc of schedules) {
        if (sc.dayOfWeek === dayId && period >= sc.startPeriod && period <= sc.endPeriod) {
          return {
            isStart: period === sc.startPeriod,
            span: sc.endPeriod - sc.startPeriod + 1,
            colorIdx: (enr.section?.id || idx) % 5,
            sectionCode: enr.section?.sectionCode,
            courseName: enr.section?.course?.name,
            roomCode: sc.room?.roomCode || 'N/A',
            periodRange: `Tiết ${sc.startPeriod}-${sc.endPeriod}`,
          };
        }
      }
    }
    return null;
  };

  /* ==================== FLOATING TOAST COMPONENT ==================== */
  const ToastBanner = msg ? (
    <div className="toast-container no-print">
      <div className={`toast-box ${msg.type}`}>
        <Icon name={msg.type === 'success' ? 'check' : 'alert'} size={18} />
        <span>{msg.text}</span>
        <button className="toast-close" onClick={() => setMsg(null)}>✕</button>
      </div>
    </div>
  ) : null;

  /* ==================== MÀN HÌNH ĐĂNG NHẬP ==================== */
  if (!user) {
    return (
      <div className="login-wrapper">
        {ToastBanner}
        <div className="login-hero">
          <div className="hero-content" style={{ margin: 'auto 0' }}>
            <div className="hero-badge">ĐẠI HỌC THÁI NGUYÊN • ICTU</div>
            <h1 className="hero-title">Hệ Thống Đăng Ký Tín Chỉ Và Hỗ Trợ Quản Lý Học Tập</h1>
          </div>
          <div style={{ fontSize: 12.5, opacity: 0.78, position: 'relative', zIndex: 1 }}>
            Khóa Luận Tốt Nghiệp Ngành CNTT • Phạm Công Phúc (DTC235200592)
          </div>
        </div>

        <div className="login-form-panel">
          <div className="login-card">
            <div className="login-logo-mark">ICTU</div>
            <h2>Đăng Nhập Cổng Đào Tạo</h2>
            <p className="login-subtitle">Nhập mã định danh và mật khẩu để truy cập phân hệ của bạn</p>

            <form onSubmit={handleLogin}>
              <div className="form-group">
                <label className="form-label">Mã Định Danh / Tên Đăng Nhập</label>
                <input
                  className="form-control"
                  value={username}
                  onChange={(e) => setUsername(e.target.value)}
                  placeholder="Nhập MSV, Mã GV hoặc admin"
                  required
                />
              </div>

              <div className="form-group">
                <label className="form-label">Mật Khẩu</label>
                <input
                  type="password"
                  className="form-control"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  placeholder="Nhập mật khẩu"
                  required
                />
              </div>

              <button type="submit" className="btn btn-primary" style={{ width: '100%', padding: '11px', marginTop: 4 }} disabled={loading}>
                {loading ? 'Đang Xác Thực Tài Khoản...' : 'Đăng Nhập Hệ Thống'}
              </button>
            </form>

            <div style={{ marginTop: 24, paddingTop: 18, borderTop: '1px solid var(--border)' }}>
              <div style={{ fontSize: 12, color: 'var(--text-muted)', fontWeight: 600 }}>
                Chọn Nhanh Tài Khoản Kiểm Thử (Mật Khẩu: 123456):
              </div>
              <div className="demo-pills">
                <button
                  type="button"
                  className={`demo-pill-btn ${username === 'DTC235200592' ? 'active-pill' : ''}`}
                  onClick={() => quickFillAccount('DTC235200592')}
                >
                  Sinh Viên
                </button>
                <button
                  type="button"
                  className={`demo-pill-btn ${username === 'GV001' ? 'active-pill' : ''}`}
                  onClick={() => quickFillAccount('GV001')}
                >
                  GV Môn 1
                </button>
                <button
                  type="button"
                  className={`demo-pill-btn ${username === 'GV002' ? 'active-pill' : ''}`}
                  onClick={() => quickFillAccount('GV002')}
                >
                  GV Môn 2
                </button>
                <button
                  type="button"
                  className={`demo-pill-btn ${username === 'admin' ? 'active-pill' : ''}`}
                  onClick={() => quickFillAccount('admin')}
                >
                  Phòng ĐT
                </button>
              </div>
            </div>
          </div>
        </div>
      </div>
    );
  }

  /* ==================== MENU ĐIỀU HƯỚNG THEO VAI TRÒ ==================== */
  const menuItems =
    user.role === 'ROLE_STUDENT'
      ? [
          { key: 'register', label: 'Đăng Ký Học Phần', icon: 'book' },
          { key: 'timetable', label: 'Thời Khóa Biểu Tuần', icon: 'calendar' },
          { key: 'grades', label: 'Kết Quả Học Tập & GPA', icon: 'award' },
        ]
      : user.role === 'ROLE_LECTURER'
      ? [
          { key: 'grading', label: 'Nhập Điểm Học Phần', icon: 'edit' },
          { key: 'grades', label: 'Bảng Điểm Đã Nhập', icon: 'award' },
        ]
      : [
          { key: 'admin-sections', label: 'Mở Lớp & Xếp Lịch', icon: 'layers' },
          { key: 'admin-tuition', label: 'Quản Lý Học Phí', icon: 'credit-card' },
          { key: 'grades', label: 'Quản Lý & Khóa Điểm', icon: 'shield' },
        ];

  const roleDisplayName =
    user.role === 'ROLE_STUDENT'
      ? 'Sinh Viên'
      : user.role === 'ROLE_LECTURER'
      ? 'Giảng Viên'
      : 'Phòng Đào Tạo';

  const isAdmin = user.role === 'ROLE_ADMIN' || user.role === 'ROLE_ACADEMIC';

  return (
    <div className="app-shell">
      {ToastBanner}

      {/* SIDEBAR */}
      <aside className="sidebar">
        <div className="sidebar-brand">
          <div className="brand-logo">ICTU</div>
          <div>
            <div className="brand-title" style={{ fontWeight: 800, fontSize: 15, color: '#fff', letterSpacing: '0.3px' }}>
              CỔNG ĐÀO TẠO
            </div>
            <div style={{ fontSize: 11.5, color: '#94a3b8' }}>Quản Lý Tín Chỉ &amp; Học Tập</div>
          </div>
        </div>

        <div className="sidebar-user">
          <div className="user-avatar">{user.fullName?.charAt(0) || 'U'}</div>
          <div style={{ minWidth: 0 }}>
            <div
              style={{
                fontWeight: 600,
                fontSize: 13.5,
                color: '#fff',
                whiteSpace: 'nowrap',
                overflow: 'hidden',
                textOverflow: 'ellipsis',
              }}
            >
              {user.fullName}
            </div>
            <div style={{ fontSize: 11.5, color: '#38bdf8', fontWeight: 600 }}>
              {roleDisplayName} • {user.username}
            </div>
          </div>
        </div>

        <div className="nav-section-label">Chức Năng Phân Hệ</div>
        <nav className="nav-menu">
          {menuItems.map((item) => (
            <button
              key={item.key}
              className={`nav-item ${activeTab === item.key ? 'active' : ''}`}
              onClick={() => setActiveTab(item.key)}
            >
              <Icon name={item.icon} size={17} />
              <span>{item.label}</span>
            </button>
          ))}
        </nav>

        <div className="sidebar-footer">
          <button
            className="btn btn-secondary"
            style={{ width: '100%', background: 'rgba(255,255,255,0.08)', color: '#e2e8f0', border: 'none', justifyContent: 'flex-start' }}
            onClick={() => setShowPwdModal(true)}
          >
            <Icon name="lock" size={16} />
            <span>Đổi Mật Khẩu</span>
          </button>
          <button
            className="btn btn-secondary"
            style={{ width: '100%', background: 'rgba(239,68,68,0.18)', color: '#fecaca', border: 'none', justifyContent: 'flex-start' }}
            onClick={() => setUser(null)}
          >
            <Icon name="logout" size={16} />
            <span>Đăng Xuất Hệ Thống</span>
          </button>
        </div>
      </aside>

      {/* MAIN AREA */}
      <div className="main-area">
        <header className="topbar">
          <div>
            <div style={{ fontWeight: 700, fontSize: 16.5, color: 'var(--text-main)' }}>
              {menuItems.find((m) => m.key === activeTab)?.label || 'Bảng Điều Khiển'}
            </div>
            <div style={{ fontSize: 12, color: 'var(--text-muted)' }}>
              Trường Đại Học Công Nghệ Thông Tin Và Truyền Thông – Đại Học Thái Nguyên
            </div>
          </div>

          <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
            <span className="semester-chip">
              <Icon name="calendar" size={14} />
              Học Kỳ 1 • 2026–2027
            </span>
            <button className="btn btn-secondary" onClick={() => loadData(user)}>
              <Icon name="refresh" size={15} />
              <span>Làm Mới</span>
            </button>
          </div>
        </header>

        <main className="content-body">
          {/* ==================== THẺ THỐNG KÊ SINH VIÊN ==================== */}
          {user.role === 'ROLE_STUDENT' && (
            <div className="stats-grid">
              <div className="stat-card">
                <div>
                  <span className="stat-label">Tín Chỉ Đăng Ký Trong Kỳ</span>
                  <span className="stat-value">{tuition.totalCredits || 0} / 25 TC</span>
                  <div className="stat-sub">Định Mức Tối Đa 25 Tín Chỉ</div>
                </div>
                <div className="stat-icon-box" style={{ background: '#e0f2fe', color: '#0284c7' }}>
                  <Icon name="book" size={20} />
                </div>
              </div>

              <div className="stat-card">
                <div>
                  <span className="stat-label">Học Phí Tạm Tính</span>
                  <span className="stat-value" style={{ color: 'var(--primary)' }}>
                    {Number(tuition.totalAmount || 0).toLocaleString('vi-VN')} đ
                  </span>
                  <div className="stat-sub">Đơn Giá: 674.100 đ / Tín Chỉ</div>
                </div>
                <div className="stat-icon-box" style={{ background: '#f3e8ff', color: '#7e22ce' }}>
                  <Icon name="credit-card" size={20} />
                </div>
              </div>

              <div className="stat-card">
                <div>
                  <span className="stat-label">Trạng Thái Học Phí</span>
                  <span
                    className="stat-value"
                    style={{ color: tuition.status === 'PAID' ? 'var(--success)' : 'var(--danger)' }}
                  >
                    {tuition.status === 'PAID' ? 'ĐÃ NỘP' : 'CHƯA NỘP'}
                  </span>
                  <div className="stat-sub">
                    {tuition.status === 'PAID' ? 'Đã Xác Nhận Bởi Phòng ĐT' : 'Vui Lòng Hoàn Tất Đúng Hạn'}
                  </div>
                </div>
                <div
                  className="stat-icon-box"
                  style={{
                    background: tuition.status === 'PAID' ? '#dcfce7' : '#fee2e2',
                    color: tuition.status === 'PAID' ? '#15803d' : '#b91c1c',
                  }}
                >
                  <Icon name="shield" size={20} />
                </div>
              </div>

              <div className="stat-card">
                <div>
                  <span className="stat-label">GPA Tích Lũy (Hệ 4 / Hệ 10)</span>
                  <span className="stat-value" style={{ color: 'var(--accent)' }}>
                    {studentGpaStats.gpa4}{' '}
                    <span style={{ fontSize: 14, color: 'var(--text-muted)', fontWeight: 600 }}>
                      ({studentGpaStats.avg10})
                    </span>
                  </span>
                  <div className="stat-sub">Xếp Loại: <b>{studentGpaStats.rank}</b></div>
                </div>
                <div className="stat-icon-box" style={{ background: '#dcfce7', color: '#15803d' }}>
                  <Icon name="award" size={20} />
                </div>
              </div>
            </div>
          )}

          {/* ==================== TAB SINH VIÊN: ĐĂNG KÝ TÍN CHỈ ==================== */}
          {user.role === 'ROLE_STUDENT' && activeTab === 'register' && (
            <>
              <div className="card">
                <div className="card-header">
                  <h3 className="card-title">
                    <Icon name="book" size={18} />
                    <span>1. Danh Sách Lớp Học Phần Đang Mở Đăng Ký ({filteredSections.length})</span>
                  </h3>
                  <div className="filter-bar">
                    <input
                      className="form-control"
                      style={{ width: 250 }}
                      placeholder="Tìm mã lớp, mã HP, tên môn..."
                      value={searchQuery}
                      onChange={(e) => setSearchQuery(e.target.value)}
                    />
                    <select
                      className="form-control"
                      style={{ width: 165 }}
                      value={statusFilter}
                      onChange={(e) => setStatusFilter(e.target.value)}
                    >
                      <option value="ALL">Tất Cả Trạng Thái</option>
                      <option value="OPEN">Còn Chỗ (OPEN)</option>
                      <option value="FULL">Đã Đầy (FULL)</option>
                    </select>
                  </div>
                </div>

                <div className="table-wrap">
                  <table>
                    <thead>
                      <tr>
                        <th>Mã Lớp HP</th>
                        <th>Tên Học Phần</th>
                        <th>Số TC</th>
                        <th>Lịch Học &amp; Phòng</th>
                        <th>Sĩ Số Lớp</th>
                        <th>Trạng Thái</th>
                        <th>Thao Tác</th>
                      </tr>
                    </thead>
                    <tbody>
                      {filteredSections.map((sec) => {
                       const isRegistered = enrollments.some((e) => e.section?.id === sec.id && (!e.status || e.status === 'REGISTERED'));
                        const ratio = sec.maxSeats ? Math.min(100, Math.round((sec.currentSeats / sec.maxSeats) * 100)) : 0;
                        const barColor = ratio >= 100 ? '#dc2626' : ratio >= 85 ? '#d97706' : '#16a34a';

                        return (
                          <tr key={sec.id}>
                            <td><b>{sec.sectionCode}</b></td>
                            <td>
                              <div style={{ fontWeight: 600 }}>{sec.course?.name}</div>
                              <div style={{ fontSize: 12, color: 'var(--text-muted)' }}>Mã HP: {sec.course?.code}</div>
                            </td>
                            <td><span className="badge badge-info">{sec.course?.credits} TC</span></td>
                            <td>
                              {sec.schedules?.length > 0 ? (
                                sec.schedules.map((sc) => (
                                  <div key={sc.id} style={{ fontSize: 13 }}>
                                    Thứ {sc.dayOfWeek} (Tiết {sc.startPeriod}–{sc.endPeriod}) • <b>{sc.room?.roomCode}</b>
                                  </div>
                                ))
                              ) : (
                                <span style={{ color: 'var(--text-muted)', fontSize: 12 }}>Chưa Xếp Lịch</span>
                              )}
                            </td>
                            <td>
                              <div style={{ fontWeight: 600, fontSize: 13 }}>
                                {sec.currentSeats}/{sec.maxSeats}
                              </div>
                              <div className="seat-bar-bg">
                                <div className="seat-bar-fill" style={{ width: `${ratio}%`, background: barColor }} />
                              </div>
                            </td>
                            <td>
                              <span className={`badge ${sec.status === 'OPEN' ? 'badge-success' : 'badge-danger'}`}>
                                {sec.status}
                              </span>
                            </td>
                            <td>
                              <button
                                className="btn btn-primary btn-sm"
                                disabled={isRegistered || sec.status !== 'OPEN'}
                                onClick={() => handleRegister(sec.id)}
                              >
                                {isRegistered ? 'Đã Đăng Ký' : sec.status !== 'OPEN' ? 'Hết Chỗ' : 'Đăng Ký'}
                              </button>
                            </td>
                          </tr>
                        );
                      })}
                    </tbody>
                  </table>
                </div>
              </div>

              <div className="card">
                <div className="card-header">
                  <h3 className="card-title">
                    <Icon name="check" size={18} />
                    <span>2. Danh Sách Học Phần Đã Đăng Ký Trong Học Kỳ ({enrollments.length} Lớp)</span>
                  </h3>
                </div>
                <div className="table-wrap">
                  <table>
                    <thead>
                      <tr>
                        <th>Mã Phiếu</th>
                        <th>Mã Lớp HP</th>
                        <th>Tên Học Phần</th>
                        <th>Số TC</th>
                        <th>Thời Gian Đăng Ký</th>
                        <th>Thao Tác</th>
                      </tr>
                    </thead>
                    <tbody>
                      {enrollments.length === 0 ? (
                        <tr>
                          <td colSpan="6" style={{ textAlign: 'center', color: 'var(--text-muted)', padding: 28 }}>
                            Bạn chưa đăng ký lớp học phần nào trong học kỳ này.
                          </td>
                        </tr>
                      ) : (
                        enrollments.map((enr) => (
                          <tr key={enr.id}>
                            <td>#{enr.id}</td>
                            <td><b>{enr.section?.sectionCode}</b></td>
                            <td style={{ fontWeight: 500 }}>{enr.section?.course?.name}</td>
                            <td><span className="badge badge-info">{enr.section?.course?.credits} TC</span></td>
                            <td>{enr.registeredAt ? new Date(enr.registeredAt).toLocaleString('vi-VN') : '-'}</td>
                            <td>
                              <button className="btn btn-danger btn-sm" onClick={() => handleDrop(enr.id)}>
                                Hủy Học Phần
                              </button>
                            </td>
                          </tr>
                        ))
                      )}
                    </tbody>
                  </table>
                </div>
              </div>
            </>
          )}

          {/* ==================== TAB SINH VIÊN: THỜI KHÓA BIỂU TUẦN ==================== */}
          {user.role === 'ROLE_STUDENT' && activeTab === 'timetable' && (
            <div className="card">
              <div className="card-header">
                <h3 className="card-title">
                  <Icon name="calendar" size={18} />
                  <span>Thời Khóa Biểu Cá Nhân Dạng Lưới Tuần (HK1 2026–2027)</span>
                </h3>
                <button className="btn btn-secondary btn-sm no-print" onClick={() => window.print()}>
                  <Icon name="printer" size={15} />
                  <span>In Thời Khóa Biểu</span>
                </button>
              </div>
              <div className="table-wrap">
                <table className="timetable-grid">
                  <thead>
                    <tr>
                      <th className="period-col">Tiết / Giờ</th>
                      {DAYS.map((d) => (
                        <th key={d.id}>{d.label}</th>
                      ))}
                    </tr>
                  </thead>
                  <tbody>
                    {PERIODS.map((period) => (
                      <tr key={period}>
                        <td className="period-col">
                          <div>Tiết {period}</div>
                          <div style={{ fontSize: 10.5, fontWeight: 400, color: '#64748b' }}>{PERIOD_HOURS[period]}</div>
                        </td>
                        {DAYS.map((day) => {
                          const slot = getScheduleAt(day.id, period);
                          if (!slot) return <td key={day.id} />;
                          if (!slot.isStart) return null;
                          return (
                            <td key={day.id} rowSpan={slot.span}>
                              <div className={`schedule-slot slot-color-${slot.colorIdx}`}>
                                <div style={{ fontWeight: 700, fontSize: 12.5 }}>{slot.courseName}</div>
                                <div style={{ fontSize: 11.5, opacity: 0.9 }}>{slot.sectionCode}</div>
                                <div style={{ fontSize: 11, marginTop: 4 }}>
                                  Phòng: <b>{slot.roomCode}</b> • {slot.periodRange}
                                </div>
                              </div>
                            </td>
                          );
                        })}
                      </tr>
                    ))}
                  </tbody>
                </table>
              </div>
            </div>
          )}

          {/* ==================== TAB GIẢNG VIÊN: NHẬP ĐIỂM ==================== */}
          {user.role === 'ROLE_LECTURER' && activeTab === 'grading' && (
            <div className="card">
              <div className="card-header">
                <div>
                  <h3 className="card-title">
                    <Icon name="edit" size={18} />
                    <span>Nhập Điểm Thành Phần Chuẩn Quy Chế ICTU</span>
                  </h3>
                  <div style={{ fontSize: 13, color: 'var(--primary)', fontWeight: 600, marginTop: 4 }}>
                    Học Phần Được Phân Công Phụ Trách: {user.assignedCourse || 'Đang Cập Nhật'}
                  </div>
                </div>
              </div>

              <form
                onSubmit={handleCalculateGrade}
                style={{ display: 'grid', gridTemplateColumns: '2.3fr 1fr 1fr 1fr 1fr', gap: 14 }}
              >
                <div>
                  <label className="form-label">Chọn Sinh Viên &amp; Lớp Học Phần</label>
                  <select
                    className="form-control"
                    value={gradeForm.enrollmentId}
                    onChange={(e) => setGradeForm({ ...gradeForm, enrollmentId: Number(e.target.value) })}
                    required
                  >
                    {activeEnrollments.length === 0 ? (
                      <option value="">-- Chưa Có Sinh Viên Đăng Ký Môn Này --</option>
                    ) : (
                      activeEnrollments.map((enr) => (
                        <option key={enr.id} value={enr.id}>
                          #{enr.id} • {enr.student?.studentCode} — {enr.section?.sectionCode}
                        </option>
                      ))
                    )}
                  </select>
                </div>
                <div>
                  <label className="form-label">Chuyên Cần (5%)</label>
                  <input
                    type="number"
                    step="0.1"
                    min="0"
                    max="10"
                    className="form-control"
                    value={gradeForm.cc}
                    onChange={(e) => setGradeForm({ ...gradeForm, cc: e.target.value })}
                    required
                  />
                </div>
                <div>
                  <label className="form-label">Điểm LMS (15%)</label>
                  <input
                    type="number"
                    step="0.1"
                    min="0"
                    max="10"
                    className="form-control"
                    value={gradeForm.lms}
                    onChange={(e) => setGradeForm({ ...gradeForm, lms: e.target.value })}
                    required
                  />
                </div>
                <div>
                  <label className="form-label">Thực Hành (30%)</label>
                  <input
                    type="number"
                    step="0.1"
                    min="0"
                    max="10"
                    className="form-control"
                    value={gradeForm.th}
                    onChange={(e) => setGradeForm({ ...gradeForm, th: e.target.value })}
                    required
                  />
                </div>
                <div>
                  <label className="form-label">Thi Kết Thúc (50%)</label>
                  <input
                    type="number"
                    step="0.1"
                    min="0"
                    max="10"
                    className="form-control"
                    value={gradeForm.thi}
                    onChange={(e) => setGradeForm({ ...gradeForm, thi: e.target.value })}
                    required
                  />
                </div>

                <div style={{ gridColumn: 'span 5' }} className="grade-preview-bar">
                  <div className="grade-preview-metrics">
                    <span>
                      Xem Trước Kết Quả Quy Đổi: <b>{liveGradePreview.score10}</b> (Hệ 10)
                    </span>
                    <span>
                      Điểm Chữ: <span className="badge badge-success">{liveGradePreview.letter}</span>
                    </span>
                    <span>
                      Thang 4: <b>{liveGradePreview.gpa}</b> ({liveGradePreview.rank})
                    </span>
                  </div>
                  <button type="submit" className="btn btn-primary" disabled={activeEnrollments.length === 0}>
                    <Icon name="check" size={16} />
                    <span>Lưu Điểm &amp; Quy Đổi Thang 4</span>
                  </button>
                </div>
              </form>
            </div>
          )}

          {/* ==================== TAB PHÒNG ĐÀO TẠO: MỞ LỚP ==================== */}
          {isAdmin && activeTab === 'admin-sections' && (
            <>
              <div className="card">
                <div className="card-header">
                  <h3 className="card-title">
                    <Icon name="layers" size={18} />
                    <span>Mở Lớp Học Phần Mới &amp; Phân Bổ Phòng Học</span>
                  </h3>
                </div>
                <form
                  onSubmit={handleCreateSection}
                  style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 14 }}
                >
                  <div>
                    <label className="form-label">Mã Lớp Học Phần</label>
                    <input
                      className="form-control"
                      value={sectionForm.sectionCode}
                      onChange={(e) => setSectionForm({ ...sectionForm, sectionCode: e.target.value })}
                      required
                    />
                  </div>
                  <div>
                    <label className="form-label">Chọn Học Phần</label>
                    {uniqueCourses.length > 0 ? (
                      <select
                        className="form-control"
                        value={sectionForm.courseId}
                        onChange={(e) => setSectionForm({ ...sectionForm, courseId: Number(e.target.value) })}
                      >
                        {uniqueCourses.map((c) => (
                          <option key={c.id} value={c.id}>
                            {c.code} - {c.name} ({c.credits} TC)
                          </option>
                        ))}
                      </select>
                    ) : (
                      <input
                        type="number"
                        className="form-control"
                        value={sectionForm.courseId}
                        onChange={(e) => setSectionForm({ ...sectionForm, courseId: e.target.value })}
                        required
                      />
                    )}
                  </div>
                  <div>
                    <label className="form-label">Sĩ Số Tối Đa</label>
                    <input
                      type="number"
                      className="form-control"
                      value={sectionForm.maxSeats}
                      onChange={(e) => setSectionForm({ ...sectionForm, maxSeats: e.target.value })}
                      required
                    />
                  </div>
                  <div>
                    <label className="form-label">ID Phòng Học</label>
                    <input
                      type="number"
                      className="form-control"
                      value={sectionForm.roomId}
                      onChange={(e) => setSectionForm({ ...sectionForm, roomId: e.target.value })}
                      required
                    />
                  </div>
                  <div>
                    <label className="form-label">Thứ Trong Tuần (2–7)</label>
                    <input
                      type="number"
                      min="2"
                      max="7"
                      className="form-control"
                      value={sectionForm.dayOfWeek}
                      onChange={(e) => setSectionForm({ ...sectionForm, dayOfWeek: e.target.value })}
                      required
                    />
                  </div>
                  <div>
                    <label className="form-label">Tiết Bắt Đầu</label>
                    <input
                      type="number"
                      min="1"
                      max="12"
                      className="form-control"
                      value={sectionForm.startPeriod}
                      onChange={(e) => setSectionForm({ ...sectionForm, startPeriod: e.target.value })}
                      required
                    />
                  </div>
                  <div>
                    <label className="form-label">Tiết Kết Thúc</label>
                    <input
                      type="number"
                      min="1"
                      max="12"
                      className="form-control"
                      value={sectionForm.endPeriod}
                      onChange={(e) => setSectionForm({ ...sectionForm, endPeriod: e.target.value })}
                      required
                    />
                  </div>
                  <div style={{ display: 'flex', alignItems: 'flex-end' }}>
                    <button type="submit" className="btn btn-primary" style={{ width: '100%' }}>
                      + Mở Lớp Học Phần
                    </button>
                  </div>
                </form>
              </div>

              <div className="card">
                <div className="card-header">
                  <h3 className="card-title">Danh Sách Toàn Bộ Lớp Học Phần Hiện Có ({sections.length} Lớp)</h3>
                </div>
                <div className="table-wrap">
                  <table>
                    <thead>
                      <tr>
                        <th>Mã Lớp HP</th>
                        <th>Tên Học Phần</th>
                        <th>Số TC</th>
                        <th>Lịch Học &amp; Phòng</th>
                        <th>Sĩ Số</th>
                        <th>Trạng Thái</th>
                      </tr>
                    </thead>
                    <tbody>
                      {sections.map((sec) => (
                        <tr key={sec.id}>
                          <td><b>{sec.sectionCode}</b></td>
                          <td>{sec.course?.name}</td>
                          <td><span className="badge badge-info">{sec.course?.credits} TC</span></td>
                          <td>
                            {sec.schedules?.map((sc) => (
                              <span key={sc.id}>
                                Thứ {sc.dayOfWeek} (Tiết {sc.startPeriod}–{sc.endPeriod}) - <b>{sc.room?.roomCode}</b>
                              </span>
                            ))}
                          </td>
                          <td><b>{sec.currentSeats}/{sec.maxSeats}</b></td>
                          <td>
                            <span className={`badge ${sec.status === 'OPEN' ? 'badge-success' : 'badge-danger'}`}>
                              {sec.status}
                            </span>
                          </td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
              </div>
            </>
          )}

          {/* ==================== TAB PHÒNG ĐÀO TẠO: QUẢN LÝ HỌC PHÍ ==================== */}
          {isAdmin && activeTab === 'admin-tuition' && (
            <div className="card">
              <div className="card-header">
                <h3 className="card-title">
                  <Icon name="credit-card" size={18} />
                  <span>Quản Lý &amp; Xác Nhận Thu Học Phí Sinh Viên</span>
                </h3>
              </div>
              <div className="table-wrap">
                <table>
                  <thead>
                    <tr>
                      <th>Mã Hóa Đơn</th>
                      <th>ID Sinh Viên</th>
                      <th>Tổng Tín Chỉ</th>
                      <th>Số Tiền Phải Nộp</th>
                      <th>Trạng Thái</th>
                      <th>Thao Tác</th>
                    </tr>
                  </thead>
                  <tbody>
                    {allTuitions.length === 0 ? (
                      <tr>
                        <td colSpan="6" style={{ textAlign: 'center', padding: 24, color: 'var(--text-muted)' }}>
                          Chưa có hóa đơn học phí nào trên hệ thống.
                        </td>
                      </tr>
                    ) : (
                      allTuitions.map((inv) => (
                        <tr key={inv.id}>
                          <td>#{inv.id}</td>
                          <td>SV #{inv.studentId}</td>
                          <td>{inv.totalCredits} TC</td>
                          <td><b>{Number(inv.totalAmount).toLocaleString('vi-VN')} đ</b></td>
                          <td>
                            <span className={`badge ${inv.status === 'PAID' ? 'badge-success' : 'badge-danger'}`}>
                              {inv.status}
                            </span>
                          </td>
                          <td>
                            <button
                              className="btn btn-primary btn-sm"
                              disabled={inv.status === 'PAID'}
                              onClick={() => handleConfirmPay(inv.id)}
                            >
                              {inv.status === 'PAID' ? 'Đã Xác Nhận' : 'Xác Nhận Đã Nộp'}
                            </button>
                          </td>
                        </tr>
                      ))
                    )}
                  </tbody>
                </table>
              </div>
            </div>
          )}

          {/* ==================== BẢNG ĐIỂM TỔNG HỢP ==================== */}
          {(activeTab === 'grades' || activeTab === 'grading') && (
            <div className="card">
              <div className="card-header">
                <h3 className="card-title">
                  <Icon name="award" size={18} />
                  <span>Bảng Điểm Tổng Hợp Học Phần ({filteredGrades.length} Bản Ghi)</span>
                </h3>
                <div className="filter-bar no-print">
                  {user.role !== 'ROLE_STUDENT' && (
                    <input
                      className="form-control"
                      style={{ width: 220 }}
                      placeholder="Tìm mã sinh viên..."
                      value={gradeSearch}
                      onChange={(e) => setGradeSearch(e.target.value)}
                    />
                  )}
                  <button className="btn btn-secondary btn-sm" onClick={() => window.print()}>
                    <Icon name="printer" size={15} />
                    <span>In Bảng Điểm</span>
                  </button>
                </div>
              </div>

              <div className="table-wrap">
                <table>
                  <thead>
                    <tr>
                      <th>Sinh Viên</th>
                      <th>Học Phần</th>
                      <th>CC (5%)</th>
                      <th>LMS (15%)</th>
                      <th>TH (30%)</th>
                      <th>Thi (50%)</th>
                      <th>Tổng (10)</th>
                      <th>Điểm Chữ</th>
                      <th>Hệ 4</th>
                      <th>Trạng Thái</th>
                      {user.role === 'ROLE_LECTURER' && <th>Sửa Điểm</th>}
                      {isAdmin && <th>Khóa Sổ</th>}
                    </tr>
                  </thead>
                  <tbody>
                    {filteredGrades.length === 0 ? (
                      <tr>
                        <td colSpan="12" style={{ textAlign: 'center', color: 'var(--text-muted)', padding: 28 }}>
                          Chưa có dữ liệu điểm học phần.
                        </td>
                      </tr>
                    ) : (
                      filteredGrades.map((g) => (
                        <tr key={g.id}>
                          <td><b>{g.enrollment?.student?.studentCode}</b></td>
                          <td>{g.enrollment?.section?.course?.name}</td>
                          <td>{g.attendanceScore}</td>
                          <td>{g.lmsQuizScore}</td>
                          <td>{g.skillTestScore}</td>
                          <td>{g.finalExamScore}</td>
                          <td><b>{g.totalScore10}</b></td>
                          <td>
                            <span className={`badge ${g.letterGrade === 'F' ? 'badge-danger' : 'badge-success'}`}>
                              {g.letterGrade}
                            </span>
                          </td>
                          <td><b>{g.gpaPoint}</b></td>
                          <td>
                            <span className={`badge ${g.isLocked ? 'badge-danger' : 'badge-info'}`}>
                              {g.isLocked ? 'Đã Khóa Sổ' : 'Đang Mở'}
                            </span>
                          </td>
                          {user.role === 'ROLE_LECTURER' && (
                            <td>
                              <button
                                className="btn btn-secondary btn-sm"
                                disabled={g.isLocked}
                                onClick={() => {
                                  setActiveTab('grading');
                                  setGradeForm({
                                    enrollmentId: g.enrollment?.id,
                                    cc: g.attendanceScore,
                                    lms: g.lmsQuizScore,
                                    th: g.skillTestScore,
                                    thi: g.finalExamScore,
                                  });
                                  window.scrollTo({ top: 0, behavior: 'smooth' });
                                }}
                              >
                                Chọn Sửa
                              </button>
                            </td>
                          )}
                          {isAdmin && (
                            <td>
                              <button className="btn btn-secondary btn-sm" onClick={() => handleToggleLockGrade(g.id)}>
                                {g.isLocked ? 'Mở Khóa' : 'Khóa Điểm'}
                              </button>
                            </td>
                          )}
                        </tr>
                      ))
                    )}
                  </tbody>
                </table>
              </div>
            </div>
          )}
        </main>
      </div>

      {/* ==================== MODAL ĐỔI MẬT KHẨU ==================== */}
      {showPwdModal && (
        <div className="modal-backdrop" onClick={() => setShowPwdModal(false)}>
          <div className="modal-box" onClick={(e) => e.stopPropagation()}>
            <h3 style={{ marginTop: 0, marginBottom: 6, color: 'var(--primary-dark)' }}>Đổi Mật Khẩu Tài Khoản</h3>
            <p style={{ marginTop: 0, marginBottom: 18, fontSize: 13, color: 'var(--text-muted)' }}>
              Mật khẩu mới sẽ được mã hóa an toàn bằng chuẩn BCrypt
            </p>
            <form onSubmit={handleChangePassword}>
              <div className="form-group">
                <label className="form-label">Mật Khẩu Hiện Tại</label>
                <input
                  type="password"
                  className="form-control"
                  value={pwdForm.oldPassword}
                  onChange={(e) => setPwdForm({ ...pwdForm, oldPassword: e.target.value })}
                  required
                />
              </div>
              <div className="form-group">
                <label className="form-label">Mật Khẩu Mới (Tối Thiểu 6 Ký Tự)</label>
                <input
                  type="password"
                  className="form-control"
                  value={pwdForm.newPassword}
                  onChange={(e) => setPwdForm({ ...pwdForm, newPassword: e.target.value })}
                  required
                />
              </div>
              <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 10, marginTop: 18 }}>
                <button type="button" className="btn btn-secondary" onClick={() => setShowPwdModal(false)}>
                  Hủy Bỏ
                </button>
                <button type="submit" className="btn btn-primary">
                  Lưu Mật Khẩu Mới
                </button>
              </div>
            </form>
          </div>
        </div>
      )}

      {/* ==================== FLOATING AI CHATBOT WIDGET ==================== */}
      {chatOpen && (
        <div className="chatbot-window no-print">
          <div className="chatbot-header">
            <div>
              <div style={{ fontWeight: 700, fontSize: 14, display: 'flex', alignItems: 'center' }}>
                <span className="online-dot" />
                Trợ Lý Ảo AI Đào Tạo ICTU
              </div>
              <div style={{ fontSize: 11, opacity: 0.85, marginTop: 2 }}>
                Tư Vấn Quy Chế &amp; Phân Tích Dữ Liệu Thời Gian Thực
              </div>
            </div>
            <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
              <button
                type="button"
                onClick={() =>
                  setChatHistory([
                    {
                      sender: 'bot',
                      text: 'Đã làm mới cuộc trò chuyện. Tôi có thể hỗ trợ gì cho bạn?',
                    },
                  ])
                }
                style={{
                  background: 'rgba(255,255,255,0.16)',
                  border: 'none',
                  color: '#fff',
                  fontSize: 11,
                  padding: '4px 8px',
                  borderRadius: 6,
                  cursor: 'pointer',
                }}
              >
                Làm Mới
              </button>
              <button
                onClick={() => setChatOpen(false)}
                style={{ background: 'transparent', border: 'none', color: '#fff', fontSize: 16, cursor: 'pointer' }}
              >
                ✕
              </button>
            </div>
          </div>

          <div className="chatbot-messages">
            {chatHistory.map((m, idx) => (
              <div key={idx} className={`chat-msg ${m.sender}`}>
                {m.text}
              </div>
            ))}
            {chatLoading && (
              <div className="chat-msg bot" style={{ fontStyle: 'italic', color: 'var(--text-muted)' }}>
                Trợ Lý AI Đang Phân Tích Dữ Liệu...
              </div>
            )}
            <div ref={chatEndRef} />
          </div>

          <div className="chatbot-quick-chips">
            {user.role === 'ROLE_STUDENT' && (
              <>
                <button type="button" className="chip-btn" onClick={() => handleAskChatbot('Gợi ý môn học không trùng lịch')}>
                  Gợi Ý Môn Học
                </button>
                <button type="button" className="chip-btn" onClick={() => handleAskChatbot('Xem lịch học của tôi')}>
                  Lịch Học Của Tôi
                </button>
                <button type="button" className="chip-btn" onClick={() => handleAskChatbot('Tư vấn tiến độ của tôi')}>
                  Tiến Độ &amp; GPA
                </button>
                <button type="button" className="chip-btn" onClick={() => handleAskChatbot('Tính điểm 9 8.5 8 8.5')}>
                  Tính Thử Điểm
                </button>
              </>
            )}

            {user.role === 'ROLE_LECTURER' && (
              <>
                <button type="button" className="chip-btn" onClick={() => handleAskChatbot('Thống kê lớp của tôi')}>
                  Thống Kê Lớp Phụ Trách
                </button>
                <button type="button" className="chip-btn" onClick={() => handleAskChatbot('Công thức tính điểm ICTU?')}>
                  Quy Chế Tính Điểm
                </button>
                <button type="button" className="chip-btn" onClick={() => handleAskChatbot('Tính điểm 8.5 8 7.5 8')}>
                  Tính Thử Điểm
                </button>
              </>
            )}

            {isAdmin && (
              <>
                <button type="button" className="chip-btn" onClick={() => handleAskChatbot('Báo cáo tổng hợp đào tạo')}>
                  Báo Cáo Toàn Trường
                </button>
                <button type="button" className="chip-btn" onClick={() => handleAskChatbot('Thống kê học phí')}>
                  Thống Kê Học Phí
                </button>
                <button type="button" className="chip-btn" onClick={() => handleAskChatbot('Lớp học phần nào còn chỗ?')}>
                  Lớp Còn Chỗ
                </button>
              </>
            )}
          </div>

          <form
            className="chatbot-input-bar"
            onSubmit={(e) => {
              e.preventDefault();
              handleAskChatbot();
            }}
          >
            <input
              className="form-control"
              placeholder="Hỏi AI (VD: Gợi ý môn, Tính điểm 9 8 8 8.5)..."
              value={chatInput}
              onChange={(e) => setChatInput(e.target.value)}
            />
            <button type="submit" className="btn btn-primary" disabled={chatLoading}>
              Gửi
            </button>
          </form>
        </div>
      )}

      <button className="chatbot-fab no-print" onClick={() => setChatOpen(!chatOpen)}>
        <Icon name="bot" size={18} />
        <span>{chatOpen ? 'Đóng Trợ Lý AI' : 'Trợ Lý AI ICTU'}</span>
      </button>
    </div>
  );
}