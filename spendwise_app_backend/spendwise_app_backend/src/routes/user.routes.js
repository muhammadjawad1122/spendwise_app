import { Router } from "express";
import protect from "../middlewares/auth.js";
import { updateMe, changePassword } from "../controllers/user.controller.js";

const router = Router();

router.use(protect);

router.patch("/me", updateMe);
router.patch("/me/password", changePassword);

export default router;